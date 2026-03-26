#!/usr/bin/env python3
import os
import sys
import re
import argparse
import glob
from datetime import datetime

ISSUES_DIR = '/root/.openclaw/workspace/projects/issue_db'

def ensure_dir():
    if not os.path.exists(ISSUES_DIR):
        os.makedirs(ISSUES_DIR)

def get_next_id():
    ensure_dir()
    files = glob.glob(os.path.join(ISSUES_DIR, 'ISSUE-*.md'))
    max_id = 0
    for f in files:
        m = re.search(r'ISSUE-(\d+)\.md', os.path.basename(f))
        if m:
            num = int(m.group(1))
            if num > max_id:
                max_id = num
    return f"ISSUE-{max_id + 1:03d}"

def parse_issue(filepath):
    if not os.path.exists(filepath):
        return None, None
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    m = re.match(r'^---\n(.*?)\n---\n(.*)', content, re.DOTALL)
    if not m:
        return None, content
    
    header_str = m.group(1)
    body = m.group(2)
    
    metadata = {}
    for line in header_str.split('\n'):
        if ':' in line:
            k, v = line.split(':', 1)
            metadata[k.strip()] = v.strip()
            
    return metadata, body

def save_issue(filepath, metadata, body):
    ensure_dir()
    lines = ['---']
    keys = ['id', 'title', 'project', 'type', 'status', 'priority', 'created', 'resolution_commit']
    for k in keys:
        if k in metadata:
            lines.append(f"{k}: {metadata[k]}")
    for k, v in metadata.items():
        if k not in keys:
            lines.append(f"{k}: {v}")
    lines.append('---')
    if body.startswith('\n'):
        lines.append(body[1:])
    else:
        lines.append(body)
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines))
    import subprocess
    subprocess.run(["git", "-C", ISSUES_DIR, "add", filepath], check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    issue_id_val = metadata.get('id', 'issue')
    subprocess.run(["git", "-C", ISSUES_DIR, "commit", "-m", f"chore(issue): update {issue_id_val}"], check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def cmd_create(args):
    issue_id = get_next_id()
    filepath = os.path.join(ISSUES_DIR, f"{issue_id}.md")
    
    metadata = {
        'id': issue_id,
        'title': args.title,
        'project': args.project,
        'type': args.type,
        'status': 'open',
        'priority': args.priority,
        'created': datetime.now().strftime('%Y-%m-%d')
    }
    
    save_issue(filepath, metadata, args.body if args.body else f"\n# {args.title}\n\nDescription goes here.\n")
    print(filepath)

def cmd_list(args):
    ensure_dir()
    files = glob.glob(os.path.join(ISSUES_DIR, 'ISSUE-*.md'))
    issues = []
    for f in files:
        meta, _ = parse_issue(f)
        if meta:
            issues.append(meta)
            
    if args.project:
        issues = [i for i in issues if i.get('project') == args.project]
    if args.status:
        issues = [i for i in issues if i.get('status') == args.status]
    if args.type:
        issues = [i for i in issues if i.get('type') == args.type]
        
    issues.sort(key=lambda x: x.get('id', ''))
    
    print("| ID | Project | Type | Status | Priority | Title |")
    print("|---|---|---|---|---|---|")
    for i in issues:
        print(f"| {i.get('id','')} | {i.get('project','')} | {i.get('type','')} | {i.get('status','')} | {i.get('priority','')} | {i.get('title','')} |")

def cmd_show(args):
    filepath = os.path.join(ISSUES_DIR, f"{args.id}.md")
    if not os.path.exists(filepath):
        print(f"Issue {args.id} not found.", file=sys.stderr)
        sys.exit(1)
        
    with open(filepath, 'r', encoding='utf-8') as f:
        print(f.read())

def cmd_update(args):
    filepath = os.path.join(ISSUES_DIR, f"{args.id}.md")
    meta, body = parse_issue(filepath)
    if meta is None:
        print(f"Issue {args.id} not found or invalid format.", file=sys.stderr)
        sys.exit(1)
        
    if args.status:
        meta['status'] = args.status
    if args.commit:
        meta['resolution_commit'] = args.commit
        
    save_issue(filepath, meta, body)
    print(f"Updated {args.id}")

def main():
    parser = argparse.ArgumentParser(description="Local Issue Tracker")
    subparsers = parser.add_subparsers(dest="command", required=True)
    
    p_create = subparsers.add_parser('create')
    p_create.add_argument('--title', required=True)
    p_create.add_argument('--project', required=True)
    p_create.add_argument('--type', required=True)
    p_create.add_argument('--priority', required=True)
    p_create.add_argument('--body')
    
    p_list = subparsers.add_parser('list')
    p_list.add_argument('--project')
    p_list.add_argument('--status')
    p_list.add_argument('--type')
    
    p_show = subparsers.add_parser('show')
    p_show.add_argument('id')
    
    p_update = subparsers.add_parser('update')
    p_update.add_argument('id')
    p_update.add_argument('--status')
    p_update.add_argument('--commit')
    
    args = parser.parse_args()
    
    if args.command == 'create':
        cmd_create(args)
    elif args.command == 'list':
        cmd_list(args)
    elif args.command == 'show':
        cmd_show(args)
    elif args.command == 'update':
        cmd_update(args)

if __name__ == '__main__':
    main()
