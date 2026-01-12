#!/usr/bin/env python3
"""
NoteTimeline App Icon Generator
Design: Temporal Clarity - Clock + Note concept with blue-purple gradient
"""

from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math
import os

def create_gradient(size, color1, color2, direction='diagonal'):
    """Create a smooth gradient image"""
    img = Image.new('RGBA', size)
    pixels = img.load()

    for y in range(size[1]):
        for x in range(size[0]):
            if direction == 'diagonal':
                # Diagonal gradient from top-left to bottom-right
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
    rad = math.radians(angle - 90)  # -90 to start from 12 o'clock
    end_x = center[0] + length * math.cos(rad)
    end_y = center[1] + length * math.sin(rad)
    draw.line([center, (end_x, end_y)], fill=color, width=width)

def create_app_icon(size=1024):
    """Create the main app icon"""

    # Colors - Blue to Purple gradient
    blue = (59, 130, 246)      # #3B82F6
    purple = (168, 85, 247)    # #A855F7
    white = (255, 255, 255)

    # Create gradient background
    icon = create_gradient((size, size), blue, purple, 'diagonal')
    draw = ImageDraw.Draw(icon)

    center = size // 2

    # === Clock Circle ===
    clock_radius = int(size * 0.32)
    clock_center = (center - int(size * 0.05), center - int(size * 0.08))

    # Clock outline (thick white circle)
    outline_width = int(size * 0.025)
    draw.ellipse(
        [clock_center[0] - clock_radius, clock_center[1] - clock_radius,
         clock_center[0] + clock_radius, clock_center[1] + clock_radius],
        outline=white, width=outline_width
    )

    # Clock hands
    hand_color = white
    # Hour hand (pointing to ~10)
    hour_length = int(clock_radius * 0.5)
    draw_clock_hand(draw, clock_center, hour_length, 300, int(size * 0.025), hand_color)

    # Minute hand (pointing to ~2)
    minute_length = int(clock_radius * 0.7)
    draw_clock_hand(draw, clock_center, minute_length, 60, int(size * 0.018), hand_color)

    # Center dot
    dot_radius = int(size * 0.02)
    draw.ellipse(
        [clock_center[0] - dot_radius, clock_center[1] - dot_radius,
         clock_center[0] + dot_radius, clock_center[1] + dot_radius],
        fill=hand_color
    )

    # === Note/Text Lines ===
    line_start_x = center + int(size * 0.05)
    line_y_start = center + int(size * 0.12)
    line_width = int(size * 0.35)
    line_height = int(size * 0.022)
    line_spacing = int(size * 0.055)
    line_radius = line_height // 2

    # Three lines representing text/notes (rounded rectangles)
    line_lengths = [1.0, 0.75, 0.5]  # Decreasing lengths

    for i, length_ratio in enumerate(line_lengths):
        y = line_y_start + i * line_spacing
        actual_width = int(line_width * length_ratio)

        # Draw rounded rectangle (pill shape)
        draw.rounded_rectangle(
            [line_start_x, y, line_start_x + actual_width, y + line_height],
            radius=line_radius,
            fill=white
        )

    return icon

def create_icon_sizes(base_icon, output_dir):
    """Create all required iOS icon sizes"""
    sizes = [
        (1024, 'AppIcon-1024.png'),      # App Store
        (180, 'AppIcon-60@3x.png'),       # iPhone @3x
        (120, 'AppIcon-60@2x.png'),       # iPhone @2x
        (167, 'AppIcon-83.5@2x.png'),     # iPad Pro
        (152, 'AppIcon-76@2x.png'),       # iPad
        (87, 'AppIcon-29@3x.png'),        # Settings @3x
        (80, 'AppIcon-40@2x.png'),        # Spotlight @2x
        (58, 'AppIcon-29@2x.png'),        # Settings @2x
        (40, 'AppIcon-40.png'),           # Spotlight
    ]

    os.makedirs(output_dir, exist_ok=True)

    for size, filename in sizes:
        resized = base_icon.resize((size, size), Image.LANCZOS)
        resized.save(os.path.join(output_dir, filename), 'PNG')
        print(f"Created {filename}")

def main():
    output_dir = '/Users/sam/code/github/kaelen/notes-timeline/NoteTimeline/Assets'
    os.makedirs(output_dir, exist_ok=True)

    # Create main icon
    print("Creating app icon...")
    icon = create_app_icon(1024)

    # Save main icon
    icon_path = os.path.join(output_dir, 'AppIcon-1024.png')
    icon.save(icon_path, 'PNG')
    print(f"Saved: {icon_path}")

    # Create all sizes
    print("\nCreating all icon sizes...")
    create_icon_sizes(icon, output_dir)

    print("\nDone!")

if __name__ == '__main__':
    main()
