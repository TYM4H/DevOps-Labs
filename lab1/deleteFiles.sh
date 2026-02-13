#!/bin/bash

usage() {
  echo "Использование: $0 [-p] <директория> <имя_или_шаблон>"
  echo "  -p    удалить все файлы, в названии которых встречается подстрока (с учетом регистра)"
  echo "Примеры:"
  echo "  $0 ./test file.txt"
  echo "  $0 -p ./test file"
}

mode=0

while [ -n "$1" ]
do
	case "$1" in
		-p) mode=1 ;;
		-*) echo "Неизвестный ключ: $1"
			usage
			exit 1 ;;
		*) break ;;
	esac
	shift
done

if [ $# -ne 2 ]; then
	usage
	exit 1
fi

dir="$1"
name="$2"

if [ -z "$name" ]; then
  echo "Ошибка: имя/шаблон не должен быть пустым."
  exit 1
fi

if [ ! -d "$dir" ]; then
	echo " Директория $dir не найдена."
	exit 1
fi

cd "$dir" || { echo "Не удалось перейти в директорию $dir"; exit 1; }

if [ "$mode" -eq 0 ]; then
	if [ ! -e "./$name" ]; then
		echo "Файла с таким именем не существует: $name"
		exit 1
	fi
	if [ ! -f "./$name" ]; then
		echo "$name не  является файлом."
		exit 1
	fi
	rm -- "./$name"
	echo "Удален файл $dir/$name"
else
	deleted=0
	found=0

	for f in ./*; do
		[ -e "$f" ] || continue
		[ -f "$f" ] || continue

		base="$(basename "$f")"

		if [[ "$base" == *"$name"* ]]; then
			rm -- "./$base"
			echo "Удален файл $dir/$base"
			found=1
			deleted=$((deleted + 1))
		fi
	done

	if [ "$found" -eq 0 ]; then
		echo "Совпадений по шаблону $name не найдено"
		exit 1
	fi
	
	echo "Удалено файлов $deleted"
fi
