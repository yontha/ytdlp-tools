#!/bin/bash

# Video ismi iste
echo -e "\e[1;32mAranacak video ismi:\e[0m "
read -r query

echo -e "\e[1;34mSonuçlar getiriliyor...\e[0m\n"

# Arayüzü bozmasın diye başlık ve ID arasına basit bir "TAB" karakteri koyuyoruz (\t)
mapfile -t results < <(
  yt-dlp "ytsearch5:$query" \
  --flat-playlist \
  --print "%(title)s	%(id)s" 2>/dev/null
)

if [ ${#results[@]} -eq 0 ]; then
  echo "Sonuç bulunamadı."
  exit 1
fi

echo "SONUÇLAR:"
echo "-------------------"

for i in "${!results[@]}"; do
  # Bash ile TAB karakterinden öncesini (yani başlığı) alıyoruz
  title="${results[$i]%%	*}"
  echo "$((i+1))) $title"
done

echo ""
read -p "Seç (numara): " choice
index=$((choice-1))

# Geçersiz seçim kontrolü
if [ $index -lt 0 ] || [ $index -ge ${#results[@]} ]; then
  echo "Geçersiz seçim"
  exit 1
fi

# Bash ile TAB karakterinden sonrasını (yani video ID'sini) alıyoruz
video_id="${results[$index]##*	}"

if [ -z "$video_id" ]; then
  echo "Video ID alınamadı."
  exit 1
fi

echo ""
echo "Kalite seç:"
echo "1) En iyi"
echo "2) 720p"
echo "3) 480p"

read -p "Seç: " q

case $q in
  1) format="bestvideo+bestaudio/best" ;;
  2) format="bestvideo[height<=720]+bestaudio/best[height<=720]" ;;
  3) format="bestvideo[height<=480]+bestaudio/best[height<=480]" ;;
  *) format="best" ;;
esac

echo "Açılıyor..."

echo "Açılıyor..."

mpv "https://www.youtube.com/watch?v=$video_id" \
    --ytdl-format="$format" \
    --ytdl-raw-options="extractor-args=\"youtube:player-client=android,web\""
