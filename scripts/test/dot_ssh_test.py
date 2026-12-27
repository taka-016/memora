import importlib.util
import json
import os
import shutil
import subprocess
import tempfile
import unittest
from datetime import datetime
from unittest.mock import patch
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    'dot_export', Path(__file__).resolve().parents[2] / 'docker/dot_export.py')
export = importlib.util.module_from_spec(spec)
spec.loader.exec_module(export)


class DotExportTest(unittest.TestCase):
    def test_公開用履歴にはユーザーの指示と最終回答だけを含める(self):
        def message(role, kind, value, phase=None):
            return {'type': 'response_item', 'payload': {
                'type': 'message', 'role': role, 'phase': phase,
                'content': [{'type': kind, 'text': value}],
            }}

        records = [
            {'type': 'session_meta', 'payload': {'cwd': '/workspaces/memora'}},
            message('user', 'input_text', 'TEST_ENV=会話に入力した本文'),
            message('assistant', 'output_text', '途中経過', 'commentary'),
            message('assistant', 'output_text', '最終回答', 'final_answer'),
            message('developer', 'input_text', '設定'),
            {'type': 'response_item', 'payload': {'type': 'reasoning', 'text': '内部推論'}},
            {'type': 'response_item', 'payload': {'type': 'function_call_output', 'output': '生出力'}},
        ]
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'session.jsonl'
            path.write_text(''.join(json.dumps(record) + '\n' for record in records) + '{')
            conversation = export.read_conversation(path, '/workspaces/memora')
        self.assertEqual(conversation, [
            {'role': 'user', 'text': 'TEST_ENV=会話に入力した本文'},
            {'role': 'assistant', 'text': '最終回答'},
        ])

    def test_ワークスペース配下のセッションだけを一覧と履歴に含める(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'session.jsonl'
            workspace = Path('/workspaces/memora')
            for cwd, included in (
                ('/workspaces/memora/lib', True),
                ('/workspaces/memora-other', False),
                ('/workspaces/memora/../other', False),
            ):
                with self.subTest(cwd=cwd), patch.object(export, 'WORKSPACE', workspace):
                    path.write_text(json.dumps({'type': 'session_meta', 'payload': {'cwd': cwd}}))
                    self.assertEqual(export.belongs_to_workspace(path), included)
                    self.assertEqual(export.read_conversation(path, str(workspace)) is not None, included)

    def test_Gitの状況取得はインデックスを更新しない(self):
        with tempfile.TemporaryDirectory() as directory:
            workspace = Path(directory)
            subprocess.run(['git', 'init', '--quiet', directory], check=True)
            tracked = workspace / 'tracked.txt'
            tracked.write_text('内容')
            subprocess.run(['git', '-C', directory, 'add', tracked.name], check=True)
            subprocess.run(
                ['git', '-C', directory, '-c', 'user.name=Dot', '-c', 'user.email=dot@example.test',
                 'commit', '--quiet', '-m', '追跡ファイルを登録'], check=True)
            index = workspace / '.git/index'
            previous = index.read_bytes()
            os.utime(tracked, (100000, 100000))
            with patch.object(export, 'WORKSPACE', workspace):
                export.git('status', '--short', '--branch', '--untracked-files=no')
            self.assertEqual(index.read_bytes(), previous)

    def test_Dotを有効にした場合だけポートを公開する(self):
        root = Path(__file__).resolve().parents[2]
        base = ['docker', 'compose', '--env-file', '/dev/null', '-f', 'compose.yaml']
        for override, expected in (([], False), (['-f', 'compose.dot.yaml'], True)):
            with self.subTest(enabled=expected):
                config = json.loads(subprocess.check_output(
                    [*base, *override, 'config', '--no-env-resolution', '--format', 'json'],
                    cwd=root))
                ports = config['services']['dev']['ports']
                self.assertEqual(any(port['target'] == 2223 for port in ports), expected)

    def test_開発環境起動で既存のCompose設定を引き継ぐ(self):
        root = Path(__file__).resolve().parents[2]
        with tempfile.TemporaryDirectory() as directory:
            workspace = Path(directory)
            shutil.copy(root / 'justfile', workspace)
            for name in ('docker', 'ssh_keys', 'scripts/dev', 'bin'):
                (workspace / name).mkdir(parents=True)
            (workspace / 'ssh_keys/dot_ed25519.pub').touch()
            (workspace / 'compose.override.yaml').touch()
            (workspace / 'scripts/dev/generate_ssh_public_key.sh').write_text('exit 0\n')
            docker = workspace / 'bin/docker'
            docker.write_text('#!/bin/sh\nprintf "%s\\n" "$*" >> docker-calls\n')
            docker.chmod(0o755)
            env = dict(os.environ, PATH=f'{docker.parent}:{os.environ["PATH"]}', COMPOSE_FILE='')
            for custom, expected in (
                ('', 'compose -f compose.yaml -f compose.override.yaml -f compose.dot.yaml up'),
                ('custom.yaml', 'compose up'),
            ):
                with self.subTest(compose_file=custom):
                    (workspace / 'docker-calls').write_text('')
                    subprocess.run(['just', 'dev-up'], cwd=workspace,
                                   env=dict(env, COMPOSE_FILE=custom), check=True)
                    self.assertTrue((workspace / 'docker-calls').read_text().startswith(expected))

    def test_更新日でセッションを絞り込む(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            paths = []
            for day in (1, 2, 3, 4):
                session_id = f'12345678-1234-1234-1234-123456789ab{day}'
                path = root / f'{session_id}.jsonl'
                path.write_text(json.dumps({'type': 'session_meta', 'payload': {
                    'cwd': str(export.WORKSPACE), 'timestamp': '2026-11-01T12:00:00Z',
                }}))
                updated_at = datetime(2026, 12, day, 12).timestamp()
                os.utime(path, (updated_at, updated_at))
                paths.append((session_id, path))
            with patch.object(export, 'session_paths', return_value=paths):
                period = json.loads(export.response('sessions 2026-12-02 2026-12-03'))
                since = json.loads(export.response('sessions 2026-12-03'))
        self.assertEqual({session['id'] for session in period}, {paths[1][0], paths[2][0]})
        self.assertEqual({session['id'] for session in since}, {paths[2][0], paths[3][0]})

    def test_認証情報と環境変数を伏せる(self):
        value = 'OPENAI_API_KEY=sample-value\n-----BEGIN OPENSSH PRIVATE KEY-----\nkey-data\n-----END OPENSSH PRIVATE KEY-----'
        cleaned = export.redact(value)
        self.assertNotIn('sample-value', cleaned)
        self.assertNotIn('key-data', cleaned)

    def test_IDなしで最新セッションを取得する(self):
        session_id = '12345678-1234-1234-1234-123456789abc'
        conversation = [{'role': 'user', 'text': '直近の指示'}]
        with (
            patch.object(export, 'list_sessions', return_value=[{'id': session_id}]),
            patch.object(export, 'session_paths', return_value=[(session_id, Path('session.jsonl'))]),
            patch.object(export, 'read_conversation', return_value=conversation),
        ):
            self.assertEqual(json.loads(export.response('session latest')), conversation)

    def test_ファイル一覧と検索は公開対象だけを参照する(self):
        with (
            patch.object(export, 'git', return_value='README.md\0ssh_keys/dot_ed25519\0'),
            patch.object(export, 'read_workspace_file', return_value=b'Codex SSH') as read_file,
        ):
            self.assertEqual(json.loads(export.response('files')), ['README.md'])
            self.assertEqual(json.loads(export.response('search files codex'))['matches'],
                             [{'path': 'README.md', 'line': 1}])
        read_file.assert_called_once_with('README.md')

    def test_会話の検索は一致したセッションIDを返す(self):
        session_id = '12345678-1234-1234-1234-123456789abc'
        messages = [{'role': 'assistant', 'text': 'DotのSSH設定'}]
        with (
            patch.object(export, 'list_sessions', return_value=[{'id': session_id}]),
            patch.object(export, 'session_paths', return_value=[(session_id, Path('session.jsonl'))]),
            patch.object(export, 'read_conversation', return_value=messages),
        ):
            self.assertEqual(json.loads(export.response('search sessions ssh'))['matches'],
                             [{'id': session_id}])

    def test_許可したコマンドだけを受け付ける(self):
        self.assertEqual(export.parse_command('status'), ('status', ''))
        for command in ('', 'status; id', 'sftp', 'session ../../etc/passwd', 'file ../secret'):
            with self.subTest(command=command), self.assertRaises(ValueError):
                export.parse_command(command)


if __name__ == '__main__':
    unittest.main()
