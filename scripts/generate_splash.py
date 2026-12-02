#!/usr/bin/env python3
"""
Generates a seamless 9:20 aspect ratio (1584 x 3520) splash screen from the original artwork.
Preserves 100% of the original content without any horizontal or vertical cropping.
Seamlessly extends top atmosphere and golden halo arc, and bottom soft floral gradient.
"""
import os
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

def generate_splash():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    assets_dir = os.path.join(script_dir, '..', 'assets', 'images')
    splash_path = os.path.join(assets_dir, 'splash.png')

    # Load original image
    im = Image.open(splash_path).convert('RGB')
    orig_w, orig_h = im.size

    # Target 9:20 aspect ratio (1584 x 3520)
    target_w = orig_w
    target_h = int(orig_w * 20 / 9)
    top_pad = 352
    bot_pad = target_h - orig_h - top_pad

    arr = np.array(im)
    canvas = np.zeros((target_h, target_w, 3), dtype=np.uint8)
    canvas[top_pad:top_pad + orig_h, :] = arr

    # 1. BOTTOM EXTENSION: Mirrored soft floral blur
    bot_reflection = arr[-bot_pad:, :, :][::-1, :, :]
    bot_img = Image.fromarray(bot_reflection).filter(ImageFilter.GaussianBlur(radius=25))
    canvas[top_pad + orig_h:, :] = np.array(bot_img)

    # Smooth bottom seam
    blend = 30
    for i in range(blend):
        alpha = (i + 1) / (blend + 1)
        y_idx = top_pad + orig_h - blend + i
        canvas[y_idx] = (
            (1 - alpha) * arr[orig_h - blend + i].astype(float) +
            alpha * canvas[top_pad + orig_h + i].astype(float)
        ).astype(np.uint8)

    # 2. TOP EXTENSION: 2D smooth background gradient + blurred atmosphere
    top_reflection = arr[:top_pad, :, :][::-1, :, :]
    top_img = Image.fromarray(top_reflection).filter(ImageFilter.GaussianBlur(radius=30))
    top_arr = np.array(top_img).astype(np.float32)

    grad_x = np.linspace(0, 1, target_w).reshape(1, -1, 1)
    left_color = np.array([242.0, 222.0, 214.0]).reshape(1, 1, 3)
    right_color = np.array([30.0, 24.0, 23.0]).reshape(1, 1, 3)
    studio_grad = (1 - grad_x) * left_color + grad_x * right_color

    top_bg = np.zeros((top_pad, target_w, 3), dtype=np.float32)
    for y in range(top_pad):
        fade = 1.0 - (y / top_pad)
        top_bg[y] = (1 - 0.6 * fade) * top_arr[y] + (0.6 * fade) * studio_grad[0]

    canvas[:top_pad, :] = np.clip(top_bg, 0, 255).astype(np.uint8)

    # Smooth top seam
    for i in range(blend):
        alpha = (i + 1) / (blend + 1)
        y_idx = top_pad - blend + i
        canvas[y_idx] = (
            (1 - alpha) * canvas[y_idx].astype(float) +
            alpha * arr[i].astype(float)
        ).astype(np.uint8)

    # 3. GOLDEN HALO ARC CONTINUATION
    cx = 1191.3
    cy = 509.4 + top_pad
    r = 1058.8
    bbox = [cx - r, cy - r, cx + r, cy + r]

    overlay = Image.new('RGBA', (target_w, target_h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    # Subtle ambient glow
    draw.arc(bbox, start=205, end=238, fill=(230, 195, 145, 90), width=6)
    # Core crisp golden line
    draw.arc(bbox, start=206, end=237, fill=(215, 175, 125, 230), width=3)
    # Specular highlight
    draw.arc(bbox, start=207, end=236, fill=(245, 215, 170, 255), width=1)

    final_img = Image.alpha_composite(Image.fromarray(canvas).convert('RGBA'), overlay).convert('RGB')
    final_img.save(splash_path, format='PNG', optimize=True)
    print(f'Successfully updated {splash_path} with resolution {final_img.size}')

if __name__ == '__main__':
    generate_splash()
