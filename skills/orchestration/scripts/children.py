import argparse
import json
import os
import subprocess


def main():
    parser = argparse.ArgumentParser(description='Show direct Orchid children without transcripts.')
    parser.add_argument('parent', nargs='?', default=os.getenv('ORCHID_SESSION_ID'))
    args = parser.parse_args()
    if not args.parent:
        parser.error('supply a parent ID or set ORCHID_SESSION_ID')
    command = [os.getenv('ORCHID_BIN') or 'orchid', 'get', args.parent]
    with subprocess.Popen(command, stdout=subprocess.PIPE) as process:
        try:
            data = json.load(process.stdout)
        except ValueError:
            parser.error('invalid Orchid response')
    if process.returncode or 'children' not in data.get('metadata', {}):
        parser.error('could not read parent child metadata')
    children = data['metadata']['children'] or {}
    print('ID\tSTATUS\tVERSION\tUPDATED')
    for session, child in sorted(children.items()):
        print(session, child['status'], child.get('version', '-'),
              child.get('updated_at', '-'), sep='\t')


if __name__ == '__main__':
    main()
