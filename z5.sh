
#!/bin/bash

function analyze_word_frequency() {
  local dir="$1"
  local extension="$2"
  local top_n="$3"

  if [ ! -d "$dir" ]; then
    echo "Ошибка: Директория '$dir' не существует." >&2
    return 1
  fi

  declare -A word_counts
  local temp_file=$(mktemp)

  find "$dir" -type f -name "*.${extension}" -print0 | while IFS= read -r -d $'\0' file; do
    if [ ! -s "$file" ]; then
      echo "Предупреждение: Файл '$file' пуст. Пропускается." >&2
      continue
    fi

    if file "$file" | grep -q "text"; then
      grep -ohE "\w+" "$file" | tr '[:upper:]' '[:lower:]' | tr -d '[:punct:]' >> "$temp_file"
    else
      echo "Предупреждение: Файл '$file' не является текстовым. Пропускается." >&2
    fi
  done

  while IFS= read -r word; do
    [ -n "$word" ] && ((word_counts["$word"]++))
  done < "$temp_file"

  rm "$temp_file"

  if [ ${#word_counts[@]} -eq 0 ]; then
    echo "Предупреждение: Нет подходящих данных для анализа (файлы пустые или не содержат слов)." >&2
    return 0
  fi

  for word in "${!word_counts[@]}"; do
    printf "%s:%d\n" "$word" "${word_counts[$word]}"
  done | sort -rn -t: -k2 | head -n "$top_n" | while IFS=":" read -r word count; do
    printf "%-20s %d\n" "$word" "$count"
  done

  return 0
}

if [ $# -ne 3 ]; then
  echo "Использование: $0 <путь_к_директории> <расширение_файлов> <число_N>"
  exit 1
fi

dir="$1"
extension="$2"
top_n="$3"

if ! [[ "$top_n" =~ ^[0-9]+$ ]]; then
  echo "Ошибка: N должно быть целым числом." >&2
  exit 1
fi

analyze_word_frequency "$dir" "$extension" "$top_n"
exit $?
