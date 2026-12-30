import importlib.util
import io
import json
import os
import subprocess
import tempfile
import unittest
from contextlib import redirect_stdout
from datetime import datetime
from unittest.mock import patch
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    'ssh_view', Path(__file__).resolve().parents[2] / 'docker/ssh_view.py')
export = importlib.util.module_from_spec(spec)
spec.loader.exec_module(export)


class SshViewTest(unittest.TestCase):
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

    def test_会話の取得と検索では認証情報の値だけを伏せる(self):
        session_id = '12345678-1234-1234-1234-123456789abc'
        records = [
            {'type': 'session_meta', 'payload': {'cwd': '/workspaces/memora'}},
            {'type': 'response_item', 'payload': {
                'type': 'message', 'role': 'user', 'content': [{
                    'type': 'input_text',
                    'text': 'rclone 認証を設定\n'
                            '{"token": {"access_token":"fake-access-123","refresh_token":\n'
                            '  "fake-refresh-456","token_type":"Bearer","expiry":"2026-12-30"}}\n'
                            "refresh_tokens: ['fake-yaml-quoted', fake-yaml!plain, fake-yaml#hash, "
                            "fake-yaml'quote, fake-yaml\"quote, \"fake-yaml-double\"]\n"
                            "password: 'fake-first''fake-second'\n"
                            "'password': 'fake-python\\'fake-suffix'\n"
                            "password: 'fake-yaml-backslash\\'\n"
                            "password: 'fake-yaml-backslash\\''fake-tail'\n"
                            "settings(password='fake-ending\\'', secret='fake-next-field')",
                }],
            }},
            {'type': 'response_item', 'payload': {
                'type': 'message', 'role': 'assistant', 'phase': 'final_answer',
                'content': [{'type': 'output_text', 'text': 'client_secret = fake-secret-789'}],
            }},
        ]
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'session.jsonl'
            path.write_text(''.join(json.dumps(record) + '\n' for record in records))
            with patch.object(export, 'session_paths', return_value=[(session_id, path)]):
                conversation = json.loads(export.response('session latest'))
                self.assertEqual(conversation, [
                    {'role': 'user', 'text': 'rclone 認証を設定\n'
                                             '{"token": {"access_token":"[非公開]","refresh_token":\n'
                                             '  "[非公開]","token_type":"Bearer","expiry":"2026-12-30"}}\n'
                                             "refresh_tokens: [非公開]\n"
                                             "password: '[非公開]'\n'password': '[非公開]'\n"
                                             "password: '[非公開]'\npassword: '[非公開]'\n"
                                             "settings(password='[非公開]', secret='[非公開]')"},
                    {'role': 'assistant', 'text': 'client_secret = [非公開]'},
                ])
                for keyword in (
                    'fake-access', 'fake-refresh', 'fake-secret', 'fake-yaml',
                    'fake-first', 'fake-second', 'fake-python', 'fake-suffix', 'fake-tail',
                    'fake-ending', 'fake-next-field', '123', '456', '789',
                ):
                    with self.subTest(keyword=keyword):
                        result = json.loads(export.response(f'search sessions {keyword}'))
                        self.assertEqual(result['matches'], [])
                result = json.loads(export.response('search sessions rclone'))
                self.assertEqual(result['matches'], [{'id': session_id}])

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
                ['git', '-C', directory, '-c', 'user.name=Test', '-c', 'user.email=viewer@example.test',
                 'commit', '--quiet', '-m', '追跡ファイルを登録'], check=True)
            index = workspace / '.git/index'
            previous = index.read_bytes()
            os.utime(tracked, (100000, 100000))
            with patch.object(export, 'WORKSPACE', workspace):
                export.git('status', '--short', '--branch', '--untracked-files=no')
            self.assertEqual(index.read_bytes(), previous)

    def test_標準のCompose設定で閲覧用SSHのポートをホスト内に公開する(self):
        root = Path(__file__).resolve().parents[2]
        config = json.loads(subprocess.check_output(
            ['docker', 'compose', '--env-file', '/dev/null', '-f', 'compose.yaml',
             'config', '--no-env-resolution', '--format', 'json'], cwd=root))
        ports = {(port.get('host_ip'), str(port['published']), port['target'])
                 for port in config['services']['dev']['ports']}
        self.assertIn(('127.0.0.1', '2223', 2223), ports)
        self.assertIn((None, '2222', 22), ports)

    def test_開発用と閲覧用の認証設定を同じsshdで分ける(self):
        root = Path(__file__).resolve().parents[2]
        startup = (root / 'docker/start.sh').read_text()
        config = startup.split("<<'SSH_CONFIG'\n", 1)[1].split('\nSSH_CONFIG', 1)[0]
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory)
            key = path / 'host-key'
            subprocess.run(['ssh-keygen', '-qt', 'ed25519', '-N', '', '-f', str(key)], check=True)
            sshd_config = path / 'sshd_config'
            sshd_config.write_text(config.replace('Include /etc/ssh/sshd_config',
                                                  f'HostKey {key}'))
            options = lambda port: subprocess.check_output(
                ['/usr/sbin/sshd', '-T', '-f', str(sshd_config), '-C',
                 f'user=ssh-view,host=localhost,addr=127.0.0.1,lport={port}'], text=True)
            development = options(22)
            viewer = options(2223)
        self.assertIn('denyusers ssh-view\n', development)
        self.assertIn('forcecommand none\n', development)
        self.assertIn('allowusers ssh-view\n', viewer)
        self.assertIn('authenticationmethods publickey\n', viewer)
        self.assertIn('disableforwarding yes\n', viewer)
        self.assertIn('permittty no\n', viewer)
        self.assertIn('forcecommand /usr/bin/python3 -I ', viewer)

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

    def test_追跡ファイルの認証情報の配列を取得と検索で伏せる(self):
        for filename, content in (
            ('settings.json', b'{"refresh_tokens":["fake-first","fake-second"]}'),
            ('settings.yaml', b"refresh_tokens: ['fake-first', fake-second]"),
            ('multiline.yaml', b"refresh_tokens: [\n  'fake-first',\n  fake-second,\n]"),
            ('commented.yaml', b"refresh_tokens: ['fake-first', # comment\n  fake-second]"),
        ):
            with (
                self.subTest(filename=filename),
                patch.object(export, 'git', return_value=filename + '\0'),
                patch.object(export, 'read_workspace_file',
                             return_value=content + b'\npublic-marker'),
            ):
                result = export.response(f'file {filename}')
                self.assertIn('public-marker', result)
                for value in ('fake-first', 'fake-second'):
                    with self.subTest(value=value, operation='取得'):
                        self.assertNotIn(value, result)
                    with self.subTest(value=value, operation='検索'):
                        self.assertEqual(
                            json.loads(export.response(f'search files {value}'))['matches'], [])
                self.assertEqual(
                    json.loads(export.response('search files public-marker'))['matches'],
                    [{'path': filename, 'line': len(content.splitlines()) + 1}])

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
            patch.object(export, 'git', return_value='README.md\0ssh_keys/ssh_view_ed25519\0'),
            patch.object(export, 'read_workspace_file', return_value=b'Codex SSH') as read_file,
        ):
            self.assertEqual(json.loads(export.response('files')), ['README.md'])
            self.assertEqual(json.loads(export.response('search files codex'))['matches'],
                             [{'path': 'README.md', 'line': 1}])
        read_file.assert_called_once_with('README.md')

    def test_会話の検索は一致したセッションIDを返す(self):
        session_id = '12345678-1234-1234-1234-123456789abc'
        messages = [{'role': 'assistant', 'text': '閲覧用SSHの設定'}]
        with (
            patch.object(export, 'list_sessions', return_value=[{'id': session_id}]),
            patch.object(export, 'session_paths', return_value=[(session_id, Path('session.jsonl'))]),
            patch.object(export, 'read_conversation', return_value=messages),
        ):
            self.assertEqual(json.loads(export.response('search sessions ssh'))['matches'],
                             [{'id': session_id}])

    def test_helpとコマンド省略で使い方を表示する(self):
        outputs = []
        for env in ({'SSH_ORIGINAL_COMMAND': 'help'}, {}):
            with (
                patch.dict(os.environ, env, clear=True),
                patch.object(export.socket, 'socket') as connect,
                redirect_stdout(io.StringIO()) as stdout,
            ):
                export.serve()
                connect.assert_not_called()
                outputs.append(stdout.getvalue())
        self.assertEqual(outputs[0], outputs[1])
        for usage in ('status', 'sessions [開始日 [終了日]]', 'session latest', 'session <ID>',
                      'files', 'file <相対パス>', 'search sessions <キーワード>',
                      'search files <キーワード>'):
            self.assertIn(usage, outputs[0])

    def test_許可したコマンドだけを受け付ける(self):
        self.assertEqual(export.parse_command('status'), ('status', ''))
        for command in ('', 'status; id', 'sftp', 'session ../../etc/passwd', 'file ../secret'):
            with self.subTest(command=command), self.assertRaises(ValueError):
                export.parse_command(command)


if __name__ == '__main__':
    unittest.main()
