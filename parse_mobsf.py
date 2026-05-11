#!/usr/bin/env python3
import json
import sys

def main():
    try:
        with open('results.json', 'r') as f:
            data = json.load(f)
    except FileNotFoundError:
        print("❌ results.json not found!")
        sys.exit(1)
    except json.JSONDecodeError as e:
        print(f"❌ JSON parsing error: {e}")
        sys.exit(1)
    
    results = data.get('results', {})
    warnings = []
    
    print("\n🔍 Анализ найденных уязвимостей:\n")
    print("┌─────────────────────────────────────────────────────────────────┐")
    print("│ WARNING (Критичные)                                             │")
    print("├─────────────────────────────────────────────────────────────────┤")
    
    for rule_name, rule_data in results.items():
        severity = rule_data.get('metadata', {}).get('severity', 'UNKNOWN')
        
        if severity == 'WARNING':
            description = rule_data.get('metadata', {}).get('description', 'No description')
            files = rule_data.get('files', [])
            
            print(f"│")
            print(f"│ ⚠️  [{severity}] {rule_name}")
            print(f"│    📝 {description[:70]}...")
            print(f"│    📁 Найдено в {len(files)} файлах:")
            
            for f in files[:3]:
                file_path = f.get('file_path', 'unknown')
                line_num = f.get('line_number', '?')
                print(f"│       - {file_path}:{line_num}")
            
            if len(files) > 3:
                print(f"│       ... и еще {len(files) - 3} мест")
            print(f"│")
            warnings.append(rule_name)
    
    print("└─────────────────────────────────────────────────────────────────┘")
    
    print(f"\n📊 Статистика:")
    print(f"   🔴 WARNING уязвимостей: {len(warnings)}")
    print(f"   🟢 INFO уязвимостей: {len(results) - len(warnings)}")
    
    if len(warnings) > 0:
        print(f"\n❌❌❌ ПАЙПЛАЙН УПАЛ! Найдены реальные уязвимости уровня WARNING!")
        print(f"📋 Список проблем: {', '.join(warnings)}")
        sys.exit(1)
    else:
        print("\n✅ ПАЙПЛАЙН ПРОШЕЛ! Критичных уязвимостей не найдено.")
        sys.exit(0)

if __name__ == '__main__':
    main()