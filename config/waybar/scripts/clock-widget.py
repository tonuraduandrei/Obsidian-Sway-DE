#!/usr/bin/python3
import datetime, math, calendar, json, locale

try:
    locale.setlocale(locale.LC_TIME, "ro_RO.UTF-8")
except Exception:
    pass

now = datetime.datetime.now()

# 1. Draw an 11x23 ASCII/Braille-style circular analog clock with H, M, S arms
R = 5
W, H = R * 4 + 3, R * 2 + 1
grid = [[" " for _ in range(W)] for _ in range(H)]
cx, cy = W // 2, H // 2

# Clock outer ring & 12/3/6/9 markers
for deg in range(0, 360, 6):
    rad = math.radians(deg)
    x = round(cx + math.cos(rad) * R * 2)
    y = round(cy + math.sin(rad) * R)
    if 0 <= y < H and 0 <= x < W:
        grid[y][x] = "·"

for deg, ch in [(270, "12"), (0, "3"), (90, "6"), (180, "9")]:
    rad = math.radians(deg)
    x = round(cx + math.cos(rad) * R * 2)
    y = round(cy + math.sin(rad) * R)
    if ch == "12":
        grid[y][x - 1], grid[y][x] = "1", "2"
    else:
        grid[y][x] = ch

def draw_hand(angle_deg, length, char):
    rad = math.radians(angle_deg - 90)
    for step in range(1, length + 1):
        x = round(cx + math.cos(rad) * step * 2)
        y = round(cy + math.sin(rad) * step)
        if 0 <= y < H and 0 <= x < W:
            grid[y][x] = char

sec_deg = now.second * 6
min_deg = now.minute * 6 + now.second * 0.1
hr_deg  = (now.hour % 12) * 30 + now.minute * 0.5

draw_hand(sec_deg, R - 1, "•")  # Seconds arm
draw_hand(min_deg, R - 1, "━")  # Minute arm
draw_hand(hr_deg,  R - 2, "█")  # Hour arm
grid[cy][cx] = "◈"

clock_lines = []
for row in grid:
    line = "".join(row)
    line = line.replace("•", "<span color='#C77DFF'>•</span>")
    line = line.replace("█", "<span color='#FFFFFF'>█</span>")
    line = line.replace("━", "<span color='#E0AAFF'>━</span>")
    line = line.replace("◈", "<span color='#9D4EDD'>◈</span>")
    line = line.replace("·", "<span color='#5A4A70'>·</span>")
    clock_lines.append(line)

# Add digital readout under the analog face
time_str = now.strftime("%H:%M:%S").center(W)
clock_lines.append(f"<span color='#FFFFFF'><b>{time_str}</b></span>")

# 2. Build the monthly calendar lines
cal = calendar.TextCalendar(calendar.MONDAY)
month_weeks = cal.monthdayscalendar(now.year, now.month)
month_title = now.strftime("%B %Y").center(20)

cal_lines = [
    f"<span color='#FFFFFF'><b>{month_title}</b></span>",
    "<span color='#C77DFF'><b>Lu Ma Mi Jo Vi Sb Du</b></span>"
]
for week in month_weeks:
    row_cells = []
    for d in week:
        if d == 0:
            row_cells.append("  ")
        elif d == now.day:
            row_cells.append(f"<span color='#080510' background='#9D4EDD'><b>{d:2d}</b></span>")
        else:
            row_cells.append(f"<span color='#E0AAFF'>{d:2d}</span>")
    cal_lines.append(" ".join(row_cells))

while len(cal_lines) < len(clock_lines):
    cal_lines.append(" " * 20)

# 3. Combine side-by-side
combined = []
for i in range(max(len(clock_lines), len(cal_lines))):
    left = clock_lines[i] if i < len(clock_lines) else " " * W
    right = cal_lines[i] if i < len(cal_lines) else ""
    combined.append(f"{left}   <span color='#3D2860'>│</span>   {right}")

tooltip = f"<tt><span size='12500'>" + "\n".join(combined) + "</span></tt>"
bar_text = now.strftime("   %a %d %b  %H:%M:%S")

print(json.dumps({"text": bar_text, "tooltip": tooltip}))
