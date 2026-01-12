#!/usr/bin/env python3
"""
NoteTimeline App Store Screenshots Generator
Design: Temporal Clarity aesthetic
"""

from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os
import math

# Dimensions for iPhone 14 Pro Max
WIDTH = 1290
HEIGHT = 2796

# Colors
BLUE = (59, 130, 246)
PURPLE = (168, 85, 247)
DARK_BG = (15, 15, 20)
WHITE = (255, 255, 255)
GRAY = (156, 163, 175)

FONT_DIR = '/Users/sam/.claude/plugins/cache/anthropic-agent-skills/document-skills/00756142ab04/skills/canvas-design/canvas-fonts'

def create_gradient(size, color1, color2, direction='vertical'):
    """Create a smooth gradient"""
    img = Image.new('RGBA', size)
    pixels = img.load()

    for y in range(size[1]):
        for x in range(size[0]):
            if direction == 'diagonal':
                ratio = (x + y) / (size[0] + size[1])
            elif direction == 'horizontal':
                ratio = x / size[0]
            else:  # vertical
                ratio = y / size[1]

            r = int(color1[0] + (color2[0] - color1[0]) * ratio)
            g = int(color1[1] + (color2[1] - color1[1]) * ratio)
            b = int(color1[2] + (color2[2] - color1[2]) * ratio)
            pixels[x, y] = (r, g, b, 255)

    return img

def draw_rounded_rect(draw, coords, radius, fill=None, outline=None, width=1):
    """Draw a rounded rectangle"""
    x1, y1, x2, y2 = coords
    draw.rounded_rectangle(coords, radius=radius, fill=fill, outline=outline, width=width)

def draw_phone_mockup(img, phone_x, phone_y, phone_width, phone_height, screen_content=None):
    """Draw iPhone mockup frame"""
    draw = ImageDraw.Draw(img)

    # Phone frame (dark)
    frame_radius = int(phone_width * 0.12)
    frame_color = (30, 30, 35)
    draw_rounded_rect(draw,
        [phone_x, phone_y, phone_x + phone_width, phone_y + phone_height],
        frame_radius, fill=frame_color)

    # Screen area
    bezel = int(phone_width * 0.03)
    screen_x = phone_x + bezel
    screen_y = phone_y + bezel
    screen_w = phone_width - 2 * bezel
    screen_h = phone_height - 2 * bezel
    screen_radius = int(phone_width * 0.1)

    # Screen background
    draw_rounded_rect(draw,
        [screen_x, screen_y, screen_x + screen_w, screen_y + screen_h],
        screen_radius, fill=DARK_BG)

    # Dynamic Island
    island_width = int(phone_width * 0.35)
    island_height = int(phone_width * 0.09)
    island_x = phone_x + (phone_width - island_width) // 2
    island_y = screen_y + int(phone_width * 0.04)
    draw_rounded_rect(draw,
        [island_x, island_y, island_x + island_width, island_y + island_height],
        island_height // 2, fill=(0, 0, 0))

    return (screen_x, screen_y, screen_w, screen_h)

def create_screenshot_1():
    """Screenshot 1: Hero shot - 'Capture Every Moment'"""
    img = Image.new('RGBA', (WIDTH, HEIGHT), DARK_BG)

    # Create gradient overlay at top
    gradient = create_gradient((WIDTH, HEIGHT // 3), BLUE, PURPLE, 'diagonal')
    gradient = gradient.filter(ImageFilter.GaussianBlur(radius=50))
    gradient.putalpha(int(255 * 0.4))
    img.paste(gradient, (0, 0), gradient)

    draw = ImageDraw.Draw(img)

    # Load fonts
    try:
        title_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Bold.ttf'), 120)
        subtitle_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Regular.ttf'), 52)
    except:
        title_font = ImageFont.load_default()
        subtitle_font = ImageFont.load_default()

    # Title
    title = "Capture Every"
    title2 = "Moment"
    title_y = 200

    # Draw title with gradient effect (simulate with purple)
    draw.text((WIDTH // 2, title_y), title, font=title_font, fill=WHITE, anchor='mt')
    draw.text((WIDTH // 2, title_y + 130), title2, font=title_font, fill=PURPLE, anchor='mt')

    # Subtitle
    subtitle = "Your thoughts, beautifully organized"
    draw.text((WIDTH // 2, title_y + 300), subtitle, font=subtitle_font, fill=GRAY, anchor='mt')

    # Phone mockup
    phone_width = int(WIDTH * 0.7)
    phone_height = int(phone_width * 2.0)
    phone_x = (WIDTH - phone_width) // 2
    phone_y = HEIGHT - phone_height - 100

    screen = draw_phone_mockup(img, phone_x, phone_y, phone_width, phone_height)
    screen_x, screen_y, screen_w, screen_h = screen

    # Draw mock UI inside phone
    ui_draw = ImageDraw.Draw(img)

    # Top gradient bar (simulating the app's gradient header)
    header_gradient = create_gradient((screen_w, 200), BLUE, PURPLE, 'horizontal')
    header_gradient.putalpha(int(255 * 0.5))
    img.paste(header_gradient, (screen_x, screen_y + 80), header_gradient)

    # Nav title
    try:
        nav_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Bold.ttf'), 44)
        card_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Regular.ttf'), 32)
        time_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Regular.ttf'), 24)
    except:
        nav_font = card_font = time_font = ImageFont.load_default()

    ui_draw.text((screen_x + screen_w // 2, screen_y + 150), "笔记",
                 font=nav_font, fill=WHITE, anchor='mt')

    # Mock note cards
    card_y = screen_y + 280
    card_margin = 40
    card_width = screen_w - card_margin * 2
    card_height = 180
    card_radius = 24

    notes = [
        ("刚刚", "今天的会议很有收获"),
        ("今天 14:30", "新的想法：尝试极简设计"),
        ("昨天", "读完了《原子习惯》#读书"),
    ]

    for i, (time_text, content) in enumerate(notes):
        cy = card_y + i * (card_height + 20)
        # Card background
        draw_rounded_rect(ui_draw,
            [screen_x + card_margin, cy, screen_x + card_margin + card_width, cy + card_height],
            card_radius, fill=(38, 38, 45))

        # Time
        ui_draw.text((screen_x + card_margin + 24, cy + 24), time_text,
                     font=time_font, fill=GRAY)
        # Content
        ui_draw.text((screen_x + card_margin + 24, cy + 65), content,
                     font=card_font, fill=WHITE)

    # Tab bar
    tab_y = screen_y + screen_h - 120
    draw_rounded_rect(ui_draw,
        [screen_x, tab_y, screen_x + screen_w, screen_y + screen_h],
        0, fill=(25, 25, 30))

    # Add button in center
    btn_size = 80
    btn_x = screen_x + (screen_w - btn_size) // 2
    btn_y = tab_y - btn_size // 2
    ui_draw.ellipse([btn_x, btn_y, btn_x + btn_size, btn_y + btn_size], fill=PURPLE)
    ui_draw.text((btn_x + btn_size // 2, btn_y + btn_size // 2), "+",
                 font=nav_font, fill=WHITE, anchor='mm')

    return img

def create_screenshot_2():
    """Screenshot 2: Features - 'Personalize Your Experience'"""
    img = Image.new('RGBA', (WIDTH, HEIGHT), DARK_BG)

    # Gradient accent
    gradient = create_gradient((WIDTH, 400), PURPLE, BLUE, 'horizontal')
    gradient = gradient.filter(ImageFilter.GaussianBlur(radius=80))
    gradient.putalpha(int(255 * 0.3))
    img.paste(gradient, (0, HEIGHT - 600), gradient)

    draw = ImageDraw.Draw(img)

    try:
        title_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Bold.ttf'), 100)
        subtitle_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Regular.ttf'), 48)
        feature_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Bold.ttf'), 40)
        desc_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Regular.ttf'), 32)
    except:
        title_font = subtitle_font = feature_font = desc_font = ImageFont.load_default()

    # Title
    draw.text((WIDTH // 2, 200), "Personalize", font=title_font, fill=WHITE, anchor='mt')
    draw.text((WIDTH // 2, 320), "Your Experience", font=title_font, fill=PURPLE, anchor='mt')

    # Features
    features = [
        ("🎨", "6 Theme Colors", "Match your style"),
        ("🌙", "Dark Mode", "Easy on the eyes"),
        ("📝", "Custom Font Size", "Perfect readability"),
        ("💾", "Local Storage", "Your data stays yours"),
    ]

    feature_y = 550
    feature_spacing = 250

    for i, (icon, title, desc) in enumerate(features):
        fy = feature_y + i * feature_spacing

        # Icon circle
        circle_x = 150
        circle_size = 100
        draw.ellipse([circle_x, fy, circle_x + circle_size, fy + circle_size],
                     fill=(45, 45, 55))
        draw.text((circle_x + circle_size // 2, fy + circle_size // 2), icon,
                  font=subtitle_font, anchor='mm')

        # Text
        draw.text((300, fy + 20), title, font=feature_font, fill=WHITE)
        draw.text((300, fy + 70), desc, font=desc_font, fill=GRAY)

    # Color palette preview at bottom
    colors = [BLUE, (139, 92, 246), (236, 72, 153), (249, 115, 22), (34, 197, 94), (20, 184, 166)]
    color_size = 100
    color_spacing = 130
    color_start_x = (WIDTH - (len(colors) * color_spacing - 30)) // 2
    color_y = HEIGHT - 400

    for i, color in enumerate(colors):
        cx = color_start_x + i * color_spacing
        draw.ellipse([cx, color_y, cx + color_size, color_y + color_size], fill=color)

    return img

def create_screenshot_3():
    """Screenshot 3: Tags - 'Organize with Tags'"""
    img = Image.new('RGBA', (WIDTH, HEIGHT), DARK_BG)

    # Top gradient
    gradient = create_gradient((WIDTH, 500), BLUE, PURPLE, 'diagonal')
    gradient = gradient.filter(ImageFilter.GaussianBlur(radius=60))
    gradient.putalpha(int(255 * 0.35))
    img.paste(gradient, (0, 0), gradient)

    draw = ImageDraw.Draw(img)

    try:
        title_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Bold.ttf'), 100)
        tag_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Bold.ttf'), 36)
    except:
        title_font = tag_font = ImageFont.load_default()

    # Title
    draw.text((WIDTH // 2, 200), "Organize with", font=title_font, fill=WHITE, anchor='mt')
    draw.text((WIDTH // 2, 320), "#Tags", font=title_font, fill=PURPLE, anchor='mt')

    # Floating tags
    tags = [
        ("#读书", 200, 600, BLUE),
        ("#灵感", 800, 700, PURPLE),
        ("#工作", 400, 850, (139, 92, 246)),
        ("#生活", 900, 950, (236, 72, 153)),
        ("#学习", 250, 1050, (34, 197, 94)),
        ("#旅行", 700, 1150, (249, 115, 22)),
        ("#美食", 350, 1300, (20, 184, 166)),
        ("#电影", 850, 1400, BLUE),
        ("#音乐", 200, 1500, PURPLE),
        ("#运动", 600, 1600, (139, 92, 246)),
    ]

    for tag, x, y, color in tags:
        # Tag pill
        text_bbox = draw.textbbox((0, 0), tag, font=tag_font)
        text_width = text_bbox[2] - text_bbox[0]
        text_height = text_bbox[3] - text_bbox[1]
        pill_padding = 30
        pill_width = text_width + pill_padding * 2
        pill_height = text_height + pill_padding

        draw_rounded_rect(draw,
            [x, y, x + pill_width, y + pill_height],
            pill_height // 2, fill=color)

        draw.text((x + pill_width // 2, y + pill_height // 2), tag,
                  font=tag_font, fill=WHITE, anchor='mm')

    # Bottom text
    try:
        bottom_font = ImageFont.truetype(os.path.join(FONT_DIR, 'InstrumentSans-Regular.ttf'), 44)
    except:
        bottom_font = ImageFont.load_default()

    draw.text((WIDTH // 2, HEIGHT - 300), "Auto-detect from your notes",
              font=bottom_font, fill=GRAY, anchor='mt')
    draw.text((WIDTH // 2, HEIGHT - 220), "or add them manually",
              font=bottom_font, fill=GRAY, anchor='mt')

    return img

def main():
    output_dir = '/Users/sam/code/github/kaelen/notes-timeline/NoteTimeline/Assets/AppStore'
    os.makedirs(output_dir, exist_ok=True)

    print("Creating App Store screenshots...")

    # Screenshot 1
    print("  Creating screenshot 1: Hero shot")
    ss1 = create_screenshot_1()
    ss1.save(os.path.join(output_dir, 'screenshot_1_hero.png'), 'PNG')

    # Screenshot 2
    print("  Creating screenshot 2: Features")
    ss2 = create_screenshot_2()
    ss2.save(os.path.join(output_dir, 'screenshot_2_features.png'), 'PNG')

    # Screenshot 3
    print("  Creating screenshot 3: Tags")
    ss3 = create_screenshot_3()
    ss3.save(os.path.join(output_dir, 'screenshot_3_tags.png'), 'PNG')

    print(f"\nSaved to: {output_dir}")
    print("Done!")

if __name__ == '__main__':
    main()
