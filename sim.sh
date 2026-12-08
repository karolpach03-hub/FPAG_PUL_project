#!/usr/bin/env bash
set -e

STD="--std=08"
WAVE_FILE="wave.vcd"
SAVE_FILE="wave.gtkw"

# Pick target entity: CLI arg -> *_tb.vhd / tb_*.vhd -> fallback to "top"
if [ -n "$1" ]; then
    TOP="${1%.vhd}"
else
    TB_FILE=$(ls *_tb.vhd tb_*.vhd 2>/dev/null | head -n 1 || true)
    if [ -n "$TB_FILE" ]; then
        TOP="${TB_FILE%.vhd}"
    else
        TOP="top"
    fi
fi

# Optional second argument for stop time (e.g., 500ns)
STOP_ARG=""
if [ -n "$2" ]; then
    STOP_ARG="--stop-time=$2"
fi

echo "==> Importing .vhd files..."
ghdl -i $STD *.vhd

echo "==> Building '$TOP'..."
ghdl -m $STD "$TOP"

echo "==> Simulating '$TOP'..."
ghdl -r $STD "$TOP" --vcd="$WAVE_FILE" $STOP_ARG

echo "==> Launching GTKWave..."
if [ -f "$SAVE_FILE" ]; then
    gtkwave "$WAVE_FILE" "$SAVE_FILE" &
else
    gtkwave "$WAVE_FILE" &
fi