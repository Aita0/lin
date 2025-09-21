
#!/bin/bash

function create_backup() {
  local source_dir="$1"
  local backup_dir="$2"
  local timestamp=$(date +%Y%m%d%H%M%S)
  local archive_name="$backup_dir/backup_${timestamp}.tar.gz"

  mkdir -p "$backup_dir"
  tar -czf "$archive_name" "$source_dir"
  if [ $? -ne 0 ]; then
    echo "Ошибка: Не удалось создать архив '$archive_name'."
    return 1
  fi

  echo "Резервная копия создана: '$archive_name'"
  echo "$timestamp" > "$backup_dir/.last_backup_timestamp" 

  return 0
}

function rotate_backups() {
  local backup_dir="$1"
  local retention_days=7
  local last_backup_timestamp=$(cat "$backup_dir/.last_backup_timestamp" 2>/dev/null)

  find "$backup_dir" -type f -name "backup_*.tar.gz" | while IFS= read -r file; do
    archive_timestamp=$(echo "$file" | sed -E 's/.*backup_([0-9]{14}).tar.gz/\1/')
    if [[ -n "$archive_timestamp" ]]; then
      if [[ "$archive_timestamp" == "$last_backup_timestamp" ]]; then
        echo "Пропускаем свежую резервную копию: '$file'"
        continue
      fi
      archive_seconds=$(date -d "$archive_timestamp" +%s 2>/dev/null)
      current_seconds=$(date +%s)
      age_days=$(( (current_seconds - archive_seconds) / (60*60*24) ))

      if [[ "$age_days" -gt "$retention_days" ]]; then
        rm "$file"
        if [ $? -ne 0 ]; then
          echo "Предупреждение: Не удалось удалить старый архив '$file'." >&2
        else
          echo "Удален старый архив: '$file'"
        fi
      fi
    else
      echo "Предупреждение: Не удалось определить время создания архива '$file'. Пропускается." >&2
    fi

  done
  echo "Ротация архивов завершена."
  return 0
}

if [ -z "$1" ] || [ -z "$2" ]; then
  echo "Использование: $0 <исходная_директория> <директория_для_бэкапов>"
  exit 1
fi

source_dir="$1"
backup_dir="$2"

if [ ! -d "$source_dir" ]; then
  echo "Ошибка: Исходная директория '$source_dir' не существует."
  exit 1
fi

if ! create_backup "$source_dir" "$backup_dir"; then
  exit 1
fi

if ! rotate_backups "$backup_dir"; then
  exit 1
fi

exit 0
