#!/bin/bash
echo $#
show_menu() {
  echo "Выберите пункт меню:"
  echo "1. Текущий рабочий каталог"
  echo "2. Текущий запущенный процесс"
  echo "3. Домашний каталог"
  echo "4. Название и версия операционной системы"
  echo "5. Показать все доступные оболочки в вашей системе"
  echo "6. Текущие пользователи, вошедшие в систему"
  echo "7. Количество пользователей, вошедших в систему"
  echo "8. Информация о жестких дисках"
  echo "9. Информация о процессоре"
  echo "10. Информация о памяти"
  echo "11. Информация о файловой системе"
  echo "12. Информация об установленных пакетах ПО"
  echo "13. Вывести всю информацию на экран"
  echo "14. Выход"
  echo "Введите номер пункта:"
}


get_current_directory() {
  echo "Текущий рабочий каталог:"
  pwd
}


get_current_process() {
  echo "Текущий запущенный процесс:"
  ps -p $$ -o pid,ppid,cmd
}

get_home_directory() {
  echo "Домашний каталог:"
  echo "$HOME"
}


get_os_info() {
  echo "Название и версия операционной системы:"
  uname -a
}


get_available_shells() {
  echo "Доступные оболочки:"
  cat /etc/shells
}


get_logged_in_users() {
  echo "Текущие пользователи, вошедшие в систему:"
  w
}


get_user_count() {
  echo "Количество пользователей, вошедших в систему:"
  who | wc -l
}


get_disk_info() {
  echo "Информация о жестких дисках:"
  df -h
}


get_cpu_info() {
  echo "Информация о процессоре:"
  lscpu
}

get_memory_info() {
  echo "Информация о памяти:"
  free -h
}


get_filesystem_info() {
  echo "Информация о файловой системе:"
  df -T -h
}


get_package_info() {
  echo "Информация об установленных пакетах ПО:"
  dpkg -l
}

get_all_info() {
  echo "========================================"
  get_current_directory
  echo "========================================"
  get_current_process
  echo "========================================"
  get_home_directory
  echo "========================================"
  get_os_info
  echo "========================================"
  get_available_shells
  echo "========================================"
  get_logged_in_users
  echo "========================================"
  get_user_count
  echo "========================================"
  get_disk_info
  echo "========================================"
  get_cpu_info
  echo "========================================"
  get_memory_info
  echo "========================================"
  get_filesystem_info
  echo "========================================"
  get_package_info
  echo "========================================"
}


if [ "$#" -eq 2 ] && [ "$1" == "--tofile" ]; then
  output_file="$2"
  get_all_info > "$output_file"
  echo "Вся информация сохранена в файл: $output_file"
  exit 0
fi

while true; do
  show_menu

  read choice

  case "$choice" in
    1) get_current_directory ;;
    2) get_current_process ;;
    3) get_home_directory ;;
    4) get_os_info ;;
    5) get_available_shells ;;
    6) get_logged_in_users ;;
    7) get_user_count ;;
    8) get_disk_info ;;
    9) get_cpu_info ;;
    10) get_memory_info ;;
    11) get_filesystem_info ;;
    12) get_package_info ;;
    13) get_all_info ;;
    14) echo "Выход из программы." ; exit 0 ;;
    *) echo "Неверный ввод. Пожалуйста, выберите пункт меню от 1 до 14." ;;
  esac

  echo "Для продолжения нажмите Enter"
  read
done 

