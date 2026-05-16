#!/usr/bin/env python3
"""
MobSF Results Parser with severity filtering
Returns exit code 1 if WARNING or CRITICAL issues found
"""

import json
import sys
import os

def main():
    results_file = 'results.json'
    
    if not os.path.exists(results_file):
        print(f"❌ {results_file} not found!")
        sys.exit(1)
    
    try:
        with open(results_file, 'r') as f:
            data = json.load(f)
    except json.JSONDecodeError as e:
        print(f"❌ JSON parsing error: {e}")
        sys.exit(1)
    
    results = data.get('results', {})
    
    # Статистика по уровням
    severity_stats = {
        'CRITICAL': [],
        'WARNING': [],
        'INFO': [],
        'UNKNOWN': []
    }
    
    print("\n" + "═" * 70)
    print("🔍 MobSF SECURITY SCAN RESULTS")
    print("═" * 70)
    
    for rule_name, rule_data in results.items():
        metadata = rule_data.get('metadata', {})
        severity = metadata.get('severity', 'UNKNOWN')
        description = metadata.get('description', 'No description')
        files = rule_data.get('files', [])
        
        severity_stats.setdefault(severity, []).append(rule_name)
        
        # Иконка в зависимости от severity
        icon = {
            'CRITICAL': '🔴🔴🔴',
            'WARNING': '🟡⚠️',
            'INFO': '🔵ℹ️',
            'UNKNOWN': '⚪❓'
        }.get(severity, '📌')
        
        # Показываем все CRITICAL и WARNING, INFO - только если флаг verbose
        show_issue = severity in ['CRITICAL', 'WARNING']
        
        if show_issue:
            print(f"\n{icon} [{severity}] {rule_name}")
            print(f"   📝 {description[:100]}...")
            print(f"   📁 Found in {len(files)} location(s):")
            
            for idx, f in enumerate(files[:5]):  # Показываем первые 5
                file_path = f.get('file_path', 'unknown')
                line_num = f.get('line_number', '?')
                print(f"      {idx+1}. {file_path}:{line_num}")
            
            if len(files) > 5:
                print(f"      ... and {len(files) - 5} more locations")
    
    print("\n" + "═" * 70)
    print("📊 SUMMARY STATISTICS:")
    print(f"   🔴 CRITICAL: {len(severity_stats['CRITICAL'])}")
    print(f"   🟡 WARNING:  {len(severity_stats['WARNING'])}")
    print(f"   🔵 INFO:     {len(severity_stats['INFO'])}")
    print(f"   ⚪ UNKNOWN:  {len(severity_stats['UNKNOWN'])}")
    print("═" * 70)
    
    # Решаем, падать или нет
    total_issues = len(severity_stats['CRITICAL']) + len(severity_stats['WARNING'])
    
    if total_issues > 0:
        print(f"\n❌❌❌ PIPELINE FAILED: Found {total_issues} security issue(s)!")
        if severity_stats['CRITICAL']:
            print(f"   🔴 CRITICAL issues: {', '.join(severity_stats['CRITICAL'])}")
        if severity_stats['WARNING']:
            print(f"   🟡 WARNING issues: {', '.join(severity_stats['WARNING'])}")
        sys.exit(1)
    else:
        print("\n✅ PIPELINE PASSED: No WARNING or CRITICAL issues found!")
        sys.exit(0)

if __name__ == '__main__':
    main()
