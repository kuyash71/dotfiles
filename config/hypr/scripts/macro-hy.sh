#!/usr/bin/env bash
#
# Oyunlar için makro, açıkken:
#   ALT + orta tık   W + D + sol tık basılı tut / bırak
#   SHIFT + orta tık  sol tık basılı tut / bırak
#   üst yan tuş       sol tık tutuluyorsa hepsini bırak; değilse hepsini bırak,
#                     1'e bas, sol tıkı basılı tut
#   alt yan tuş       2'ye bas, sonra SHIFT + sağ tık (tek sefer)
#
#   macro-hy on|off     makroyu aç / kapat (~/.local/bin'deki bağlantı üzerinden)
#   macro-hy            değiştir
#   macro-hy help       tuşları listele
#   macro-hy press      W + D + sol tık (ALT + orta tık bunu çalıştırır)
#   macro-hy click      sol tık (SHIFT + orta tık bunu çalıştırır)
#   macro-hy slot1      üst yan tuş (mouse:276) bunu çalıştırır
#   macro-hy slot2      alt yan tuş (mouse:275) bunu çalıştırır
#
# Basılı tutma Hyprland kısayoluyla yapılamıyor (send_shortcut bas-bırak
# gönderiyor); bu yüzden macro-hy.py sanal klavye + fare oluşturup tuşları
# tutuyor, buradan sinyal alıyor. Kısayollar scroll-click gibi çalışma anında
# eklenir; submap_universal sayesinde oyun modunda da çalışır. Kapatınca
# basılı tuş kalmaz. Sol tıka kısayol bağlanmıyor: sanal sol tık basılıyken
# gerçek sol tık yutuluyor, bırakmak imkansızlaşıyordu.

PIDFILE="${XDG_RUNTIME_DIR:-/tmp}/kvara-macro-hy.pid"
DIR="$(dirname "$(readlink -f "$0")")"

running_pid() {
	local pid
	pid=$(cat "$PIDFILE" 2>/dev/null) || return 1
	# PID dosyası eskimiş olabilir: gerçekten macro-hy.py mi?
	grep -qa macro-hy.py "/proc/$pid/cmdline" 2>/dev/null && echo "$pid"
}

bind() {
	hyprctl eval 'hl.bind("'"$1"'", hl.dsp.exec_cmd("'"$DIR"'/macro-hy.sh '"$2"'"), { submap_universal = true })' > /dev/null
}

on() {
	# nohup: terminal kapanınca (SIGHUP) süreç de kapanmasın
	nohup python3 "$DIR/macro-hy.py" < /dev/null &> /dev/null &
	echo $! > "$PIDFILE"
	bind "ALT + mouse:274" press
	bind "SHIFT + mouse:274" click
	bind "mouse:276" slot1
	bind "mouse:275" slot2
	swayosd-client --custom-message "macro-hy aktif" --custom-icon input-mouse-symbolic
}

off() {
	hyprctl eval 'hl.unbind("ALT + mouse:274")' > /dev/null
	hyprctl eval 'hl.unbind("SHIFT + mouse:274")' > /dev/null
	hyprctl eval 'hl.unbind("mouse:276")' > /dev/null
	hyprctl eval 'hl.unbind("mouse:275")' > /dev/null
	kill "$1"
	rm -f "$PIDFILE"
	swayosd-client --custom-message "macro-hy kapalı" --custom-icon input-mouse-symbolic
}

help() {
	cat <<-'EOT'
	macro-hy [on|off|help]   aç / kapat (argümansız: değiştir)

	Makro açıkken (oyun modunda da çalışır):
	  ALT + orta tık     W + D + sol tık basılı tut / bırak
	  SHIFT + orta tık   sol tık basılı tut / bırak
	  üst yan tuş        hepsini bırak, 1'e bas, sol tık basılı tut
	                     (sol tık zaten basılıysa sadece hepsini bırakır)
	  alt yan tuş        2'ye bas, sonra SHIFT + sağ tık (tek sefer)
	EOT
}

case ${1:-toggle} in
	on) running_pid > /dev/null || on ;;
	off) pid=$(running_pid) && off "$pid" ;;
	toggle) if pid=$(running_pid); then off "$pid"; else on; fi ;;
	press) pid=$(running_pid) && kill -USR1 "$pid" ;;
	click) pid=$(running_pid) && kill -USR2 "$pid" ;;
	slot1) pid=$(running_pid) && kill -s RTMIN+1 "$pid" ;;
	slot2) pid=$(running_pid) && kill -s RTMIN+2 "$pid" ;;
	help | -h | --help) help ;;
	*)
		echo "kullanım: $0 [on|off|toggle|help|press|click|slot1|slot2]" >&2
		exit 1
		;;
esac
exit 0
