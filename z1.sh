
#!/bin/bash

draw_cell() {
  local color=$1
  case "$color" in
    "white")
      printf "%b" "\e[47m  \e[0m"
      ;;
    "black")
      printf "%b" "\e[40m  \e[0m"
      ;;
    *)
      echo "Ошибка: Неверный цвет клетки." >&2
      exit 1
      ;;
  esac
}


draw_row() {
  local row_num=$1
  local size=$2

  for (( col=1; col <= size; col++ )); do
    if (( (row_num + col) % 2 == 0 )); then
      draw_cell "white"
    else
      draw_cell "black"
    fi
  done
  echo ""
}



read -p "Введите размер шахматной доски : " size


if ! [[ "$size" =~ ^[0-9]+$ ]]; then
  echo "Ошибка: Введите целое число." >&2
  exit 1
fi


if (( size <= 0 )); then
  echo "Ошибка: Размер доски должен быть положительным." >&2
  exit 1
fi


for (( row=1; row <= size; row++ )); do
  draw_row "$row" "$size"
done

exit 0
