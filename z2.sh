
#!/bin/bash

function get_dir_size() {
  local dir="$1"
  local size=0


  while IFS= read -r -d $'\0' file; do

    file_size=$(stat -c %s "$file" 2>/dev/null)

    if [[ "$file_size" =~ ^[0-9]+$ ]]; then
      size=$((size + file_size))
    else
      echo "Предупреждение: Не удалось получить размер файла '$file'. Пропускается." >&2
    fi
  done < <(find "$dir" -type f -print0)

  echo "$size"
}


function human_readable_size() {
  local size=$1
  local suffixes=("B" "K" "M" "G" "T" "P")
  local i=0
  local float_size=$size

  while (( $(echo "$float_size > 1024" | bc -l) == 1 )) && (( $i < ${#suffixes[@]} )); do
    float_size=$(echo "scale=2; $float_size / 1024" | bc)
    i=$((i+1))
  done

  printf "%.1f%s" "$float_size" "${suffixes[$i]}"
}


if [ -z "$1" ]; then
  echo "Использование: $0 <путь_к_папке>"
  exit 1
fi

dir="$1"


if [ ! -d "$dir" ]; then
  echo "Ошибка: Директория '$dir' не существует."
  exit 1
fi


size_bytes=$(get_dir_size "$dir")


human_size=$(human_readable_size "$size_bytes")

echo "$dir: $human_size"

exit 0


