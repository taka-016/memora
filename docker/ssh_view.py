#!/usr/bin/python3
import ctypes
import errno
import grp
from datetime import date, datetime
from itertools import islice
import json
import os
import re
import socket
import socketserver
import stat
import subprocess
import sys

from pathlib import Path, PurePosixPath

WORKSPACE = Path('/workspaces/memora')
SESSIONS = Path('/root/.codex')
SOCKET = '/run/ssh-view/export.sock'
SESSION_ID = r'[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}'

HELP = """閲覧用SSH

  help                         このヘルプを表示
  status                       最新セッションとGitの変更概要を取得
  sessions [開始日 [終了日]]   セッション一覧を取得
  session latest               最新セッションの会話を取得
  session <ID>                 指定したセッションの会話を取得
  files                        追跡ファイルの一覧を取得
  file <相対パス>              指定したファイルの本文を取得
  search sessions <キーワード> 会話を検索
  search files <キーワード>    追跡ファイルを検索

日付はコンテナのタイムゾーンで YYYY-MM-DD を指定します。開始日と終了日を含みます。
検索結果は最大50件です。"""


def redact(value, *, conversation=False):
    value = re.sub(r'-----BEGIN [^-]*PRIVATE KEY-----.*?(?:-----END [^-]*PRIVATE KEY-----|\Z)',
                   '[非公開]', value, flags=re.DOTALL)
    plain_word = r'(?!#)(?:[^\s,\[\]{}:]|:(?=[^\s,\[\]{}]))+'
    plain_item = rf'''(?!["']){plain_word}(?:[ \t]+{plain_word})*'''
    quoted_item = r'''(?:"(?:\\[^\n]|[^"\\\n])*"|'(?:''|[^'\n])*')'''
    array_item = rf'(?:{quoted_item}|{plain_item})'
    array_space = r'\s*' if conversation else r'(?:\s|#[^\r\n]*(?=[\r\n]))*'
    string_array = (rf'\[{array_space}{array_item}(?:{array_space},{array_space}{array_item})*'
                    rf'{array_space}(?:,{array_space})?\]')
    if conversation:
        quoted_scalar = rf"""(?:'(?:''|\\(?='')|\\[^\n]|[^'\\\n])*'(?![\w'"])|{quoted_item})"""
        value = re.sub(
            r'(?i)(?<![\w.-])(["\x27]?[\w.-]*(?:token(?!_type\b)|password|secret|api[_-]?key|credential)'
            r'[\w.-]*["\x27]?\s*[:=]\s*)'
            rf'(?:(?=(["\x27])){quoted_scalar}|{string_array}|(?![{{\[])[^\s,}}]+)',
            lambda match: f'{match[1]}{match[2] or ""}[非公開]{match[2] or ""}', value)
    else:
        value = re.sub(
            r'(?i)(["\x27]?[\w.-]*(?:token|password|secret|api[_-]?key|credential)[\w.-]*["\x27]?\s*[:=]\s*)'
            rf'(?:(?P<array>{string_array})|"[^"\n]*"|\x27[^\x27\n]*\x27|[^\s,}}]+)',
            lambda match: match[1] + '[非公開]' + ''.join(re.findall(r'[\r\n]', match['array'] or '')),
            value)
        value = re.sub(r'(?m)^([ \t]*(?:export +)?[A-Z_][A-Z0-9_]*[ \t]*=).*', r'\1[非公開]', value)
    return re.sub(r'(?i)(bearer\s+|https?://[^\s/@:]+:)[^\s@]+|'
                  r'\b(?:sk-|gh[pousr]_|github_pat_|AIza)[\w-]{16,}', '[非公開]', value)


def is_workspace_session(record, workspace):
    cwd = record.get('payload', {}).get('cwd')
    if record.get('type') != 'session_meta' or not isinstance(cwd, str):
        return False
    path = PurePosixPath(cwd)
    return '..' not in path.parts and path.is_relative_to(workspace)


def read_conversation(path, workspace):
    messages = []
    with path.open(encoding='utf-8') as source:
        for index, line in enumerate(source):
            try:
                record = json.loads(line)
            except ValueError:
                if index == 0:
                    return None
                continue
            payload = record.get('payload', {})
            if index == 0:
                if not is_workspace_session(record, workspace):
                    return None
                continue
            if record.get('type') != 'response_item' or payload.get('type') != 'message':
                continue
            role = payload.get('role')
            if role == 'user':
                kind = 'input_text'
            elif role == 'assistant' and payload.get('phase') in (None, 'final_answer'):
                kind = 'output_text'
            else:
                continue
            content = '\n'.join(part['text'] for part in payload.get('content', [])
                                if part.get('type') == kind and isinstance(part.get('text'), str)
                                and not part['text'].lstrip().startswith('<environment_context>'))
            if content:
                messages.append({'role': role, 'text': redact(content, conversation=True)})
    return messages


def parse_command(command):
    operation, _, argument = command.partition(' ')
    if command in ('files', 'sessions', 'status'):
        return operation, ''
    if operation == 'sessions' and re.fullmatch(r'\d{4}-\d{2}-\d{2}(?: \d{4}-\d{2}-\d{2})?', argument):
        return operation, argument
    if operation == 'session' and (argument == 'latest' or re.fullmatch(SESSION_ID, argument)):
        return operation, argument
    if operation == 'search':
        scope, _, query = argument.partition(' ')
        if scope in ('files', 'sessions') and query.strip() and query.isprintable():
            return operation, argument
    if operation == 'file' and argument and '\n' not in argument:
        path = PurePosixPath(argument)
        if not path.is_absolute() and '..' not in path.parts and str(path) == argument:
            return operation, argument
    raise ValueError('status、sessions、session、files、file、search を指定してください。')


def git(*args):
    return subprocess.check_output(
        ['git', '--no-optional-locks', '-c', 'safe.directory=' + str(WORKSPACE), '-c', 'core.fsmonitor=false',
         '-C', str(WORKSPACE), *args],
        encoding='utf-8', errors='replace', stderr=subprocess.DEVNULL)


def session_paths():
    for folder in ('sessions', 'archived_sessions'):
        for path in (SESSIONS / folder).rglob('*.jsonl'):
            match = re.search(SESSION_ID + r'(?=\.jsonl$)', path.name)
            if match and not path.is_symlink():
                yield match.group(), path


def belongs_to_workspace(path):
    with path.open(encoding='utf-8') as source:
        first = json.loads(source.readline(1024 * 1024))
    return is_workspace_session(first, WORKSPACE)


def list_sessions():
    sessions = {}
    for session_id, path in session_paths():
        try:
            if session_id not in sessions and belongs_to_workspace(path):
                sessions[session_id] = {'id': session_id, 'updated_at': int(path.stat().st_mtime)}
        except (OSError, ValueError, AttributeError):
            continue
    return sorted(sessions.values(), key=lambda session: session['updated_at'], reverse=True)


def allowed_file(name):
    path = PurePosixPath(name.lower())
    return bool(name) and not any(
        part in ('.git', '.codex-attachments', 'ssh_keys')
        or part.startswith(('.env', 'id_rsa', 'id_ed25519'))
        or part.endswith(('.pem', '.key', '.p12', '.jks', '.keystore'))
        or any(word in part for word in ('credential', 'service-account', 'secret'))
        for part in path.parts)


def block_network():
    seccomp = ctypes.CDLL('libseccomp.so.2')
    seccomp.seccomp_init.argtypes = [ctypes.c_uint32]
    seccomp.seccomp_init.restype = ctypes.c_void_p
    seccomp.seccomp_syscall_resolve_name.argtypes = [ctypes.c_char_p]
    seccomp.seccomp_rule_add.argtypes = [
        ctypes.c_void_p, ctypes.c_uint32, ctypes.c_int, ctypes.c_uint,
    ]
    seccomp.seccomp_load.argtypes = [ctypes.c_void_p]
    seccomp.seccomp_release.argtypes = [ctypes.c_void_p]
    allow = 0x7fff0000
    deny = 0x00050000 | errno.EPERM
    context = seccomp.seccomp_init(allow)
    if not context:
        raise OSError('seccompの初期化に失敗しました。')
    try:
        for name in (b'socket', b'socketpair', b'connect', b'io_uring_setup'):
            syscall = seccomp.seccomp_syscall_resolve_name(name)
            if syscall < 0 or seccomp.seccomp_rule_add(context, deny, syscall, 0):
                raise OSError('seccompのルール設定に失敗しました。')
        if seccomp.seccomp_load(context):
            raise OSError('seccompの適用に失敗しました。')
    finally:
        seccomp.seccomp_release(context)


def read_workspace_file(argument):
    directory = os.open(WORKSPACE, os.O_RDONLY | os.O_DIRECTORY)
    try:
        path = PurePosixPath(argument)
        for part in path.parts[:-1]:
            child = os.open(part, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=directory)
            os.close(directory)
            directory = child
        descriptor = os.open(path.name, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK, dir_fd=directory)
        with os.fdopen(descriptor, 'rb') as source:
            mode = os.fstat(source.fileno()).st_mode
            if not stat.S_ISREG(mode) or not mode & stat.S_IROTH:
                raise ValueError('閲覧できないファイルです。')
            return source.read(1024 * 1024 + 1)
    finally:
        os.close(directory)


def tracked_files():
    return sorted({name for name in git('ls-files', '-z').split('\0') if allowed_file(name)})


def read_text_file(path):
    content = read_workspace_file(path)
    if len(content) > 1024 * 1024 or b'\0' in content:
        raise ValueError('1 MiB以下のテキストファイルを指定してください。')
    return redact(content.decode('utf-8'))


def matching_files(query):
    for path in tracked_files():
        try:
            content = read_text_file(path)
        except (ValueError, OSError):
            continue
        for line, text in enumerate(content.splitlines(), 1):
            if query in text.casefold():
                yield {'path': path, 'line': line}


def matching_sessions(query):
    paths = dict(reversed(list(session_paths())))
    for session in list_sessions():
        session_id = session['id']
        try:
            messages = read_conversation(paths[session_id], str(WORKSPACE)) or []
        except (KeyError, ValueError, OSError, AttributeError):
            continue
        if any(query in message['text'].casefold() for message in messages):
            yield {'id': session_id}


def response(command):
    operation, argument = parse_command(command)
    if operation == 'files':
        return json.dumps(tracked_files(), ensure_ascii=False)
    if operation == 'search':
        scope, _, query = argument.partition(' ')
        search = matching_files if scope == 'files' else matching_sessions
        matches = list(islice(search(query.casefold()), 51))
        return json.dumps({'matches': matches[:50], 'more': len(matches) > 50}, ensure_ascii=False)
    if operation == 'sessions':
        sessions = list_sessions()
        if argument:
            start, _, end = argument.partition(' ')
            first = date.fromisoformat(start)
            last = date.fromisoformat(end) if end else date.max
            if first > last:
                raise ValueError('終了日は開始日以降を指定してください。')
            sessions = [session for session in sessions
                        if first <= datetime.fromtimestamp(session['updated_at']).date() <= last]
        return json.dumps(sessions)
    if operation == 'session':
        if argument == 'latest':
            sessions = list_sessions()
            if not sessions:
                raise ValueError('セッションが見つかりません。')
            argument = sessions[0]['id']
        for session_id, path in session_paths():
            if session_id == argument:
                messages = read_conversation(path, str(WORKSPACE))
                if messages is not None:
                    return json.dumps(messages, ensure_ascii=False)
        raise ValueError('セッションが見つかりません。')
    if operation == 'status':
        sessions = list_sessions()
        status = {
            'latest_session': sessions[0] if sessions else None,
            'git_status': redact(git('status', '--short', '--branch', '--untracked-files=no')),
            'working_tree': redact(git('diff', '--no-ext-diff', '--no-textconv', '--stat')),
            'staged': redact(git('diff', '--cached', '--no-ext-diff', '--no-textconv', '--stat')),
            'commits': redact(git('log', '-10', '--oneline')),
        }
        return json.dumps(status, ensure_ascii=False)
    if argument not in tracked_files():
        raise ValueError('閲覧できないファイルです。')
    return read_text_file(argument)


class ExportRequest(socketserver.StreamRequestHandler):
    timeout = 5

    def handle(self):
        try:
            command = self.rfile.read(4097).decode('utf-8')
            if len(command) > 4096:
                raise ValueError('コマンドが長すぎます。')
            body = response(command).encode('utf-8')
            self.wfile.write(b'1' + body)
        except (ValueError, OSError, AttributeError, subprocess.CalledProcessError):
            self.wfile.write(b'0')


def serve():
    command = os.environ.get('SSH_ORIGINAL_COMMAND', '')
    if command in ('', 'help'):
        print(HELP)
        return
    parse_command(command)
    with socket.socket(socket.AF_UNIX) as connection:
        connection.settimeout(120)
        connection.connect(SOCKET)
        block_network()
        connection.sendall(command.encode('utf-8'))
        connection.shutdown(socket.SHUT_WR)
        if connection.recv(1) != b'1':
            raise ValueError('要求を処理できません。')
        while chunk := connection.recv(65536):
            sys.stdout.buffer.write(chunk)
    if not command.startswith('file '):
        print()


if __name__ == '__main__':
    if sys.argv[1:] == ['publish'] and os.geteuid() == 0:
        os.umask(0o077)
        Path(SOCKET).unlink(missing_ok=True)
        with socketserver.ForkingUnixStreamServer(SOCKET, ExportRequest) as server:
            server.max_children = 4
            os.chown(SOCKET, 0, grp.getgrnam('ssh-view').gr_gid)
            os.chmod(SOCKET, 0o660)
            server.serve_forever()
    else:
        try:
            serve()
        except (ValueError, OSError):
            sys.exit('要求を処理できません。コマンドの使い方は help を指定してください。')
