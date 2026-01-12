#!/usr/bin/env python3
"""
Generate alternate app icons in different color themes
"""

from PIL import Image, ImageDraw
import math
import os

def create_gradient(size, color1, color2, direction='diagonal'):
    """Create a smooth gradient image"""
    img = Image.new('RGBA', size)
    pixels = img.load()

    for y in range(size[1]):
        for x in range(size[0]):
            if direction == 'diagonal':
                ratio = (x + y) / (size[0] + size[1])
            else:
                ratio = y / size[1]

            r = int(color1[0] + (color2[0] - color1[0]) * ratio)
            g = int(color1[1] + (color2[1] - color1[1]) * ratio)
            b = int(color1[2] + (color2[2] - color1[2]) * ratio)
            pixels[x, y] = (r, g, b, 255)

    return img

def draw_clock_hand(draw, center, length, angle, width, color):
    """Draw a clock hand from center at given angle"""
    rad = math.radians(angle - 90)
    end_x = center[0] + length * math.cos(rad)
    end_y = center[1] + length * math.sin(rad)
    draw.line([center, (end_x, end_y)], fill=color, width=width)

def create_app_icon(size, color1, color2):
    """Create app icon with custom colors"""
    white = (255, 255, 255)

    icon = create_gradient((size, size), color1, color2, 'diagonal')
    draw = ImageDraw.Draw(icon)

    center = size // 2
    clock_radius = int(size * 0.32)
    clock_center = (center - int(size * 0.05), center - int(size * 0.08))

    outline_width = int(size * 0.025)
    draw.ellipse(
        [clock_center[0] - clock_radius, clock_center[1] - clock_radius,
         clock_center[0] + clock_radius, clock_center[1] + clock_radius],
        outline=white, width=outline_width
    )

    hour_length = int(clock_radius * 0.5)
    draw_clock_hand(draw, clock_center, hour_length, 300, int(size * 0.025), white)

    minute_length = int(clock_radius * 0.7)
    draw_clock_hand(draw, clock_center, minute_length, 60, int(size * 0.018), white)

    dot_radius = int(size * 0.02)
    draw.ellipse(
        [clock_center[0] - dot_radius, clock_center[1] - dot_radius,
         clock_center[0] + dot_radius, clock_center[1] + dot_radius],
        fill=white
    )

    line_start_x = center + int(size * 0.05)
    line_y_start = center + int(size * 0.12)
    line_width = int(size * 0.35)
    line_height = int(size * 0.022)
    line_spacing = int(size * 0.055)
    line_radius = line_height // 2

    line_lengths = [1.0, 0.75, 0.5]
    for i, length_ratio in enumerate(line_lengths):
        y = line_y_start + i * line_spacing
        actual_width = int(line_width * length_ratio)
        draw.rounded_rectangle(
            [line_start_x, y, line_start_x + actual_width, y + line_height],
            radius=line_radius,
            fill=white
        )

    return icon

# Color themes matching ThemeColor enum
THEMES = {
    'Default': ((59, 130, 246), (168, 85, 247)),      # Blue to Purple (default)
    'Purple': ((168, 85, 247), (236, 72, 153)),       # Purple to Pink
    'Pink': ((236, 72, 153), (251, 146, 60)),         # Pink to Orange
    'Orange': ((251, 146, 60), (234, 179, 8)),        # Orange to Yellow
    'Green': ((34, 197, 94), (20, 184, 166)),         # Green to Teal
    'Teal': ((20, 184, 166), (59, 130, 246)),         # Teal to Blue
}

def main():
    base_dir = os.path.dirname(os.path.abspath(__file__))
    output_dir = os.path.join(base_dir, '..', 'AlternateIcons')
    os.makedirs(output_dir, exist_ok=True)

    # Sizes needed for alternate icons (iPhone)
    sizes = [
        (180, '@3x'),   # 60pt @3x
        (120, '@2x'),   # 60pt @2x
    ]

    for theme_name, (color1, color2) in THEMES.items():
        print(f"Creating {theme_name} icon...")

        # Create theme directory
        theme_dir = os.path.join(output_dir, f'AppIcon-{theme_name}')
        os.makedirs(theme_dir, exist_ok=True)

        # Generate base icon at 1024
        base_icon = create_app_icon(1024, color1, color2)

        for size, suffix in sizes:
            resized = base_icon.resize((size, size), Image.LANCZOS)
            filename = f'AppIcon-{theme_name}{suffix}.png'
            resized.save(os.path.join(theme_dir, filename), 'PNG')
            print(f"  Created {filename}")

    print("\nDone! Icons created in AlternateIcons/")

if __name__ == '__main__':
    main()
