
#!/bin/bash


sort_files_by_extension() {

  folder_path="$1"


  if [ ! -d "$folder_path" ]; then
    echo "Ошибка: Папка '$folder_path' не существует."
    return 1
  fi


  find "$folder_path" -maxdepth 1 -type f -print0 | while IFS= read -r -d $'\0' file; do
    extension="${file##*.}"


    if [ -z "$extension" ]; then
      extension="no_extension"
    fi


    extension_folder_path="$folder_path/$extension"
    if [ ! -d "$extension_folder_path" ]; then
      mkdir -p "$extension_folder_path"
    fi


    filename=$(basename "$file")

    mv "$file" "$extension_folder_path/$filename"

    echo "Файл '$filename' перемещен в папку '$extension'"
  done
}


if [ $# -eq 0 ]; then
  echo "Использование: $0 <путь_к_папке>"
  exit 1
fi

folder_path="$1"


sort_files_by_extension "$folder_path"

echo "Сортировка завершена."

exit 0
