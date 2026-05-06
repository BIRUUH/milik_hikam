from pathlib import Path

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_CONNECTOR, MSO_SHAPE
from pptx.enum.text import PP_ALIGN
from pptx.util import Inches, Pt


# -----------------------------
# Theme
# -----------------------------
BG = RGBColor(242, 242, 242)
NAVY = RGBColor(47, 79, 107)
BLUE = RGBColor(46, 99, 219)
LIGHT_BLUE = RGBColor(87, 178, 230)
TEXT = RGBColor(25, 25, 25)
MUTED = RGBColor(75, 75, 75)
WHITE = RGBColor(255, 255, 255)

SLIDE_W = 13.333
SLIDE_H = 7.5

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "PRESENTASI_SLEEPS_NARATIVE.pptx"
IMG_DIR = ROOT / "uploads" / "products"


# -----------------------------
# Utilities
# -----------------------------
def add_rect(slide, x, y, w, h, fill=None, line=None, line_w=1):
    shape = slide.shapes.add_shape(
        MSO_SHAPE.RECTANGLE,
        Inches(x),
        Inches(y),
        Inches(w),
        Inches(h),
    )

    if fill is None:
        shape.fill.background()
    else:
        shape.fill.solid()
        shape.fill.fore_color.rgb = fill

    if line is None:
        shape.line.fill.background()
    else:
        shape.line.color.rgb = line
        shape.line.width = Pt(line_w)

    return shape


def add_round_rect(slide, x, y, w, h, fill=None, line=None, line_w=1, radius_adj=0.12):
    shape = slide.shapes.add_shape(
        MSO_SHAPE.ROUNDED_RECTANGLE,
        Inches(x),
        Inches(y),
        Inches(w),
        Inches(h),
    )
    shape.adjustments[0] = radius_adj

    if fill is None:
        shape.fill.background()
    else:
        shape.fill.solid()
        shape.fill.fore_color.rgb = fill

    if line is None:
        shape.line.fill.background()
    else:
        shape.line.color.rgb = line
        shape.line.width = Pt(line_w)

    return shape


def add_circle(slide, x, y, d, fill=None, line=None, line_w=1):
    shape = slide.shapes.add_shape(
        MSO_SHAPE.OVAL,
        Inches(x),
        Inches(y),
        Inches(d),
        Inches(d),
    )

    if fill is None:
        shape.fill.background()
    else:
        shape.fill.solid()
        shape.fill.fore_color.rgb = fill

    if line is None:
        shape.line.fill.background()
    else:
        shape.line.color.rgb = line
        shape.line.width = Pt(line_w)

    return shape


def set_font(run, size=18, bold=False, color=TEXT, name="Poppins"):
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.color.rgb = color
    run.font.name = name


def add_textbox(
    slide,
    x,
    y,
    w,
    h,
    text,
    size=18,
    bold=False,
    color=TEXT,
    align=PP_ALIGN.LEFT,
    line_spacing=1.2,
    font_name="Poppins",
):
    box = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = box.text_frame
    tf.clear()
    tf.word_wrap = True

    lines = text.split("\n")
    for idx, line in enumerate(lines):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.text = line
        p.alignment = align
        p.space_before = Pt(0)
        p.space_after = Pt(0)
        p.line_spacing = line_spacing
        if not p.runs:
            p.add_run()
        for run in p.runs:
            set_font(run, size=size, bold=bold, color=color, name=font_name)

    return box


def add_bullets(slide, x, y, w, h, items, size=18, color=TEXT, line_spacing=1.25):
    box = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = box.text_frame
    tf.clear()
    tf.word_wrap = True

    for idx, item in enumerate(items):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.text = f"• {item}"
        p.alignment = PP_ALIGN.LEFT
        p.space_before = Pt(0)
        p.space_after = Pt(4)
        p.line_spacing = line_spacing
        if not p.runs:
            p.add_run()
        for run in p.runs:
            set_font(run, size=size, bold=False, color=color)

    return box


def set_bg(slide):
    add_rect(slide, 0, 0, SLIDE_W, SLIDE_H, fill=BG, line=None)


def add_standard_header(slide, title, number, subtitle=None, centered=False):
    set_bg(slide)

    add_rect(slide, 0.6, 0.5, 11.9, 0.02, fill=NAVY, line=None)
    add_rect(slide, 0.6, 7.0, 12.1, 0.02, fill=NAVY, line=None)

    number_box = add_rect(slide, 12.15, 0.5, 0.7, 0.85, fill=NAVY, line=None)
    num_tf = number_box.text_frame
    num_tf.clear()
    p = num_tf.paragraphs[0]
    p.text = str(number)
    p.alignment = PP_ALIGN.CENTER
    if not p.runs:
        p.add_run()
    for run in p.runs:
        set_font(run, size=26, bold=True, color=WHITE)

    title_align = PP_ALIGN.CENTER if centered else PP_ALIGN.LEFT
    title_x = 0.75 if not centered else 2.2
    title_w = 8.5 if not centered else 8.8

    add_textbox(
        slide,
        title_x,
        0.85,
        title_w,
        0.8,
        title,
        size=34,
        bold=True,
        color=BLUE,
        align=title_align,
        line_spacing=1.0,
    )

    if subtitle:
        add_textbox(
            slide,
            0.75,
            1.45,
            10.8,
            0.5,
            subtitle,
            size=16,
            bold=False,
            color=BLUE,
            align=PP_ALIGN.LEFT,
            line_spacing=1.1,
        )


def add_connector(slide, x1, y1, x2, y2, color=NAVY, width=2):
    conn = slide.shapes.add_connector(
        MSO_CONNECTOR.STRAIGHT,
        Inches(x1),
        Inches(y1),
        Inches(x2),
        Inches(y2),
    )
    conn.line.color.rgb = color
    conn.line.width = Pt(width)
    return conn


# -----------------------------
# Slide builders
# -----------------------------
def slide_cover(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    set_bg(slide)

    add_rect(slide, 10.0, 0.0, 3.4, 3.5, fill=NAVY, line=None)
    add_rect(slide, 9.95, 0.28, 2.8, 0.02, fill=WHITE, line=None)

    logo = add_round_rect(slide, 0.8, 0.62, 0.65, 0.65, fill=LIGHT_BLUE, line=None, radius_adj=0.2)
    logo_tf = logo.text_frame
    logo_tf.clear()
    p = logo_tf.paragraphs[0]
    p.text = "S"
    p.alignment = PP_ALIGN.CENTER
    if not p.runs:
        p.add_run()
    for run in p.runs:
        set_font(run, size=28, bold=True, color=WHITE)

    add_textbox(slide, 1.58, 0.79, 2.5, 0.4, "Sleeps", size=28, bold=True, color=RGBColor(39, 52, 69))

    add_textbox(slide, 0.75, 1.9, 4.8, 0.4, "PROYEK APLIKASI WEB", size=20, color=NAVY, line_spacing=1.0)
    add_textbox(slide, 0.75, 2.24, 4.8, 0.8, "Sleeps", size=52, bold=True, color=LIGHT_BLUE, line_spacing=1.0)
    add_textbox(
        slide,
        0.75,
        3.14,
        4.8,
        1.2,
        "Aplikasi e-commerce alat tidur\nberbasis PHP dan MySQL",
        size=22,
        color=TEXT,
    )

    add_textbox(slide, 0.75, 5.65, 3.0, 0.4, "Disusun Oleh:", size=22, color=TEXT)
    add_textbox(slide, 0.75, 6.03, 4.5, 0.42, "Tim Pengembang Sleeps", size=22, bold=True, color=TEXT)

    frame = add_rect(slide, 5.75, 0.75, 6.0, 5.85, fill=None, line=NAVY, line_w=2)
    frame.shadow.inherit = False

    main_img = IMG_DIR / "Selimut.jpg"
    small_img = IMG_DIR / "Bantal.jpg"
    if main_img.exists():
        slide.shapes.add_picture(str(main_img), Inches(6.0), Inches(1.0), Inches(5.45), Inches(4.95))
    if small_img.exists():
        slide.shapes.add_picture(str(small_img), Inches(9.5), Inches(4.85), Inches(2.0), Inches(1.5))

    side = add_rect(slide, 11.4, 3.78, 0.45, 2.8, fill=NAVY, line=None)
    add_textbox(slide, 11.45, 4.15, 0.35, 2.2, "www.sleeps.local", size=12, color=WHITE)

    add_rect(slide, 4.9, 5.4, 1.15, 1.15, fill=NAVY, line=None)
    add_rect(slide, 4.9, 6.55, 2.15, 0.65, fill=NAVY, line=None)
    add_rect(slide, 0.55, 7.0, 11.2, 0.02, fill=NAVY, line=None)

    arrow = slide.shapes.add_shape(MSO_SHAPE.RIGHT_ARROW, Inches(11.2), Inches(6.72), Inches(1.2), Inches(0.32))
    arrow.fill.solid()
    arrow.fill.fore_color.rgb = NAVY
    arrow.line.fill.background()


def slide_latar_belakang(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(slide, "Latar Belakang", 1)

    paragraph = (
        "Perkembangan belanja online membuat kebutuhan sistem penjualan yang\n"
        "lebih cepat dan terstruktur menjadi semakin penting. Pada toko alat\n"
        "tidur, pencatatan manual sering menimbulkan kendala seperti stok tidak\n"
        "sinkron, data pesanan tercecer, dan proses konfirmasi yang lambat.\n"
        "\n"
        "Project Sleeps dibuat untuk menyelesaikan masalah tersebut melalui\n"
        "aplikasi web berbasis PHP yang memudahkan pengguna berbelanja,\n"
        "serta membantu admin mengelola produk, pesanan, dan komunikasi\n"
        "dalam satu sistem yang terintegrasi."
    )
    add_textbox(slide, 0.75, 2.0, 7.0, 3.8, paragraph, size=20, color=TEXT, line_spacing=1.25)

    ring = add_circle(slide, 9.6, -0.3, 3.4, fill=None, line=NAVY, line_w=22)
    ring.line.transparency = 0.1

    img_card = add_round_rect(slide, 8.1, 1.9, 3.2, 2.6, fill=LIGHT_BLUE, line=None, radius_adj=0.18)
    img_path = IMG_DIR / "Bantal.jpg"
    if img_path.exists():
        slide.shapes.add_picture(str(img_path), Inches(8.35), Inches(2.15), Inches(2.7), Inches(2.1))

    add_textbox(slide, 8.35, 4.7, 2.8, 0.5, "Sleeps", size=30, bold=True, color=LIGHT_BLUE, align=PP_ALIGN.CENTER)


def slide_tujuan(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(slide, "Tujuan Pembuatan\nAplikasi", 2)

    paragraph = (
        "Tujuan pengembangan Sleeps adalah membangun platform e-commerce\n"
        "alat tidur yang sederhana, cepat, dan mudah digunakan. Sistem ini\n"
        "membantu pengguna melakukan pembelian dari proses login hingga\n"
        "checkout secara praktis.\n\n"
        "Dari sisi teknis, project ini melatih implementasi autentikasi, manajemen\n"
        "produk, proses transaksi, dan pengelolaan data relasional di MySQL.\n"
        "Selain itu, panel admin disiapkan untuk mendukung pengelolaan\n"
        "operasional toko secara real-time."
    )
    add_textbox(slide, 0.75, 2.2, 6.0, 3.8, paragraph, size=18, color=TEXT, line_spacing=1.25)

    add_circle(slide, 8.8, 2.2, 2.9, fill=RGBColor(240, 92, 80), line=RGBColor(230, 74, 63), line_w=2)
    add_circle(slide, 9.35, 2.75, 1.8, fill=RGBColor(250, 150, 143), line=RGBColor(230, 74, 63), line_w=2)
    add_circle(slide, 9.95, 3.35, 0.6, fill=RGBColor(255, 244, 240), line=RGBColor(230, 74, 63), line_w=2)

    add_connector(slide, 8.2, 3.5, 9.7, 3.5, color=RGBColor(245, 180, 66), width=6)

    img_path = IMG_DIR / "Guling.jpg"
    if img_path.exists():
        pic = slide.shapes.add_picture(str(img_path), Inches(8.5), Inches(4.2), Inches(3.3), Inches(2.2))
        pic.line.color.rgb = NAVY

    add_rect(slide, 11.1, 5.2, 0.55, 0.55, fill=RGBColor(104, 147, 178), line=None)
    add_rect(slide, 11.65, 4.95, 0.35, 0.35, fill=RGBColor(131, 172, 201), line=None)
    add_rect(slide, 7.2, 6.2, 1.5, 1.15, fill=NAVY, line=None)


def slide_teknologi(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(slide, "Teknologi Yang Digunakan", 3, centered=True)

    tech_nodes = [
        (3.9, 2.8, "PHP", "Backend"),
        (6.2, 2.8, "MySQL", "Database"),
        (8.5, 2.8, "JS", "Interaksi"),
        (5.0, 4.4, "BS5", "UI"),
        (7.3, 4.4, "CSS3", "Styling"),
    ]

    center = add_circle(slide, 6.0, 3.6, 1.5, fill=RGBColor(246, 166, 43), line=NAVY, line_w=4)
    add_textbox(slide, 6.22, 4.05, 1.05, 0.4, "Sleeps", size=16, bold=True, color=WHITE, align=PP_ALIGN.CENTER)

    for x, y, short, label in tech_nodes:
        add_circle(slide, x, y, 1.2, fill=NAVY, line=WHITE, line_w=2)
        add_textbox(slide, x + 0.2, y + 0.35, 0.8, 0.3, short, size=18, bold=True, color=WHITE, align=PP_ALIGN.CENTER)
        add_textbox(slide, x - 0.1, y + 1.22, 1.4, 0.3, label, size=14, bold=True, color=MUTED, align=PP_ALIGN.CENTER)

        cx = x + 0.6
        cy = y + 0.6
        add_connector(slide, cx, cy, 6.75, 4.35, color=NAVY, width=1)

    add_textbox(
        slide,
        0.65,
        2.7,
        2.8,
        2.0,
        "PHP 7.4+ sebagai backend\nuntuk logic transaksi\ndan autentikasi user.",
        size=14,
        color=TEXT,
        line_spacing=1.2,
    )
    add_textbox(
        slide,
        10.0,
        2.7,
        2.7,
        2.0,
        "MySQL untuk menyimpan\ndata produk, user,\npesanan, cart, dan pesan.",
        size=14,
        color=TEXT,
        line_spacing=1.2,
    )


def _table_box(slide, x, y, title, fields):
    card = add_round_rect(slide, x, y, 2.35, 1.55, fill=RGBColor(55, 59, 72), line=RGBColor(45, 48, 58), line_w=1, radius_adj=0.06)
    head = add_rect(slide, x, y, 2.35, 0.28, fill=RGBColor(27, 30, 38), line=None)

    add_textbox(slide, x + 0.08, y + 0.03, 2.2, 0.2, title, size=10, bold=True, color=WHITE)
    add_textbox(slide, x + 0.08, y + 0.33, 2.2, 1.2, "\n".join(fields), size=8, color=RGBColor(210, 214, 225), line_spacing=1.1)


def slide_database(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(
        slide,
        "Struktur Database",
        4,
        subtitle="Tabel utama yang digunakan pada aplikasi Sleeps.",
    )

    board = add_rect(slide, 1.0, 1.85, 11.1, 4.9, fill=RGBColor(70, 72, 83), line=RGBColor(60, 62, 72), line_w=1)

    _table_box(slide, 1.35, 2.15, "users", ["id", "name", "email", "password", "created_at"])
    _table_box(slide, 4.45, 2.15, "products", ["id", "name", "details", "price", "image_01", "created_at"])
    _table_box(slide, 7.55, 2.15, "admins", ["id", "name", "password"])

    _table_box(slide, 1.35, 4.2, "cart", ["id", "user_id", "pid", "name", "price", "quantity"])
    _table_box(slide, 4.45, 4.2, "wishlist", ["id", "user_id", "pid", "name", "price"])
    _table_box(slide, 7.55, 4.2, "orders", ["id", "user_id", "method", "total_price", "payment_status"])
    _table_box(slide, 10.0, 4.2, "messages", ["id", "user_id", "email", "message", "created_at"])

    # Relationship lines
    rel = RGBColor(170, 180, 205)
    add_connector(slide, 2.5, 3.65, 2.5, 4.2, color=rel, width=1)
    add_connector(slide, 5.6, 3.65, 2.5, 4.2, color=rel, width=1)
    add_connector(slide, 5.6, 3.65, 5.6, 4.2, color=rel, width=1)
    add_connector(slide, 2.5, 3.65, 5.6, 4.2, color=rel, width=1)
    add_connector(slide, 2.5, 3.65, 8.7, 4.2, color=rel, width=1)
    add_connector(slide, 2.5, 3.65, 11.1, 4.2, color=rel, width=1)

    add_rect(slide, 9.0, 1.0, 0.32, 0.32, fill=RGBColor(95, 144, 176), line=None)
    add_rect(slide, 9.42, 1.18, 0.55, 0.55, fill=RGBColor(81, 123, 158), line=None)


def slide_fitur_akun(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(
        slide,
        "Fitur Utama Setiap Akun",
        5,
        subtitle="Aplikasi Sleeps memiliki dua peran utama: User dan Admin.",
    )

    # Left card (User)
    add_rect(slide, 0.6, 2.45, 6.0, 3.25, fill=None, line=RGBColor(117, 161, 194), line_w=1.5)
    add_rect(slide, 0.6, 2.45, 2.95, 3.25, fill=NAVY, line=None)
    add_circle(slide, 1.55, 3.15, 1.0, fill=None, line=WHITE, line_w=4)
    add_circle(slide, 1.9, 3.5, 0.3, fill=WHITE, line=None)
    add_textbox(slide, 1.2, 4.65, 1.8, 0.5, "Fitur User", size=22, bold=True, color=WHITE, align=PP_ALIGN.CENTER)

    user_items = [
        "Register dan login akun",
        "Melihat katalog produk",
        "Tambah ke keranjang / wishlist",
        "Checkout dan pilih metode bayar",
        "Lihat riwayat pesanan",
        "Kirim pesan ke admin",
    ]
    add_bullets(slide, 3.75, 2.95, 2.7, 2.8, user_items, size=15)

    # Right card (Admin)
    add_rect(slide, 6.95, 2.45, 5.75, 3.25, fill=None, line=RGBColor(117, 161, 194), line_w=1.5)
    add_rect(slide, 6.95, 2.45, 3.0, 3.25, fill=NAVY, line=None)
    add_circle(slide, 7.98, 3.1, 1.05, fill=WHITE, line=None)
    add_textbox(slide, 8.2, 3.35, 0.6, 0.3, "A", size=22, bold=True, color=NAVY, align=PP_ALIGN.CENTER)
    add_textbox(slide, 7.5, 4.55, 1.9, 0.8, "Fitur Admin", size=22, bold=True, color=WHITE, align=PP_ALIGN.CENTER)

    admin_items = [
        "Login ke panel admin",
        "CRUD data produk",
        "Kelola pesanan masuk",
        "Update status pembayaran",
        "Baca dan kelola pesan user",
        "Pantau statistik dashboard",
    ]
    add_bullets(slide, 10.05, 2.95, 2.5, 2.8, admin_items, size=15)


def _flow_step(slide, x, y, number, title):
    add_circle(slide, x, y, 1.0, fill=NAVY, line=WHITE, line_w=2)
    add_textbox(slide, x + 0.35, y + 0.28, 0.3, 0.3, str(number), size=24, bold=True, color=WHITE, align=PP_ALIGN.CENTER)
    add_textbox(slide, x - 0.25, y + 1.1, 1.5, 0.9, title, size=15, bold=True, color=TEXT, align=PP_ALIGN.CENTER, line_spacing=1.1)


def slide_alur_user(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(slide, "Alur Penggunaan User", 6)

    steps = [
        "Login /\nRegister",
        "Pilih\nproduk",
        "Tambah ke\nkeranjang",
        "Checkout\ndan bayar",
        "Lihat status\npesanan",
    ]

    x0 = 0.9
    y = 3.2
    gap = 2.35
    for i, label in enumerate(steps, start=1):
        x = x0 + (i - 1) * gap
        _flow_step(slide, x, y, i, label)
        if i < len(steps):
            arrow = slide.shapes.add_shape(
                MSO_SHAPE.CHEVRON,
                Inches(x + 1.2),
                Inches(y + 0.45),
                Inches(0.6),
                Inches(0.22),
            )
            arrow.fill.solid()
            arrow.fill.fore_color.rgb = NAVY
            arrow.line.fill.background()

    add_rect(slide, 0.7, 6.0, 0.45, 0.45, fill=RGBColor(113, 158, 191), line=None)
    add_rect(slide, 1.15, 6.45, 0.6, 0.6, fill=RGBColor(84, 126, 160), line=None)


def slide_alur_admin(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(slide, "Alur Penggunaan Admin", 7)

    steps = [
        "Login\nAdmin",
        "Dashboard\nstatistik",
        "Kelola\nproduk",
        "Kelola\npesanan",
        "Update\nstatus",
    ]

    x0 = 0.9
    y = 3.2
    gap = 2.35
    for i, label in enumerate(steps, start=1):
        x = x0 + (i - 1) * gap
        _flow_step(slide, x, y, i, label)
        if i < len(steps):
            arrow = slide.shapes.add_shape(
                MSO_SHAPE.CHEVRON,
                Inches(x + 1.2),
                Inches(y + 0.45),
                Inches(0.6),
                Inches(0.22),
            )
            arrow.fill.solid()
            arrow.fill.fore_color.rgb = NAVY
            arrow.line.fill.background()

    add_rect(slide, 11.55, 6.0, 0.45, 0.45, fill=RGBColor(113, 158, 191), line=None)
    add_rect(slide, 12.0, 6.45, 0.6, 0.6, fill=RGBColor(84, 126, 160), line=None)


def slide_crud(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(
        slide,
        "Fitur Create, Read, Update, Delete (CRUD)",
        8,
        subtitle="Implementasi CRUD berada pada modul manajemen produk di panel admin.",
    )

    left = add_round_rect(slide, 0.78, 2.6, 4.3, 3.45, fill=NAVY, line=RGBColor(71, 110, 140), line_w=1.5)
    crud_txt = (
        "Create\n"
        "• Menambahkan produk baru\n"
        "\nRead\n"
        "• Menampilkan daftar produk\n"
        "\nUpdate\n"
        "• Mengubah data produk\n"
        "\nDelete\n"
        "• Menghapus produk"
    )
    add_textbox(slide, 1.03, 2.82, 3.85, 3.1, crud_txt, size=18, color=WHITE, line_spacing=1.1)

    board = add_round_rect(slide, 6.15, 2.6, 6.55, 3.45, fill=WHITE, line=NAVY, line_w=1.5)
    add_rect(slide, 6.35, 2.95, 6.15, 0.35, fill=RGBColor(201, 218, 242), line=None)
    add_textbox(slide, 6.45, 2.98, 2.0, 0.3, "Kelola Produk", size=16, bold=True, color=TEXT)

    add_round_rect(slide, 6.5, 3.45, 1.6, 0.35, fill=BLUE, line=None, radius_adj=0.12)
    add_textbox(slide, 6.6, 3.52, 1.4, 0.2, "+ Tambah Produk", size=12, bold=True, color=WHITE)

    # Simple table rows
    headers = ["ID", "Nama Produk", "Harga", "Aksi"]
    hx = [6.45, 7.1, 10.0, 11.15]
    for i, header in enumerate(headers):
        add_textbox(slide, hx[i], 3.9, 1.0 if i != 1 else 2.7, 0.25, header, size=11, bold=True, color=MUTED)

    row_y = [4.22, 4.58, 4.94, 5.30]
    sample_rows = [
        ("1", "Bantal Premium", "75.000", "Edit | Hapus"),
        ("2", "Selimut Tebal", "35.000", "Edit | Hapus"),
        ("3", "Guling Putih", "14.000", "Edit | Hapus"),
        ("4", "Set Sprei", "120.000", "Edit | Hapus"),
    ]

    for y, row in zip(row_y, sample_rows):
        add_rect(slide, 6.4, y - 0.03, 6.0, 0.02, fill=RGBColor(228, 232, 240), line=None)
        add_textbox(slide, 6.45, y, 0.55, 0.2, row[0], size=10, color=TEXT)
        add_textbox(slide, 7.1, y, 2.7, 0.2, row[1], size=10, color=TEXT)
        add_textbox(slide, 10.0, y, 1.0, 0.2, row[2], size=10, color=TEXT)
        add_textbox(slide, 11.15, y, 1.2, 0.2, row[3], size=10, color=BLUE)

    # CRUD labels
    for x, y, label in [
        (8.2, 3.15, "Create"),
        (5.4, 4.0, "Read"),
        (10.75, 4.3, "Update"),
        (10.75, 5.15, "Delete"),
    ]:
        lb = add_rect(slide, x, y, 0.9, 0.35, fill=NAVY, line=None)
        add_textbox(slide, x + 0.06, y + 0.07, 0.8, 0.2, label, size=12, bold=True, color=WHITE, align=PP_ALIGN.CENTER)


def _draw_ui_mock(slide, x, y, w, h, title):
    add_rect(slide, x, y, w, h, fill=WHITE, line=RGBColor(170, 185, 208), line_w=1.5)
    add_rect(slide, x, y, w, 0.28, fill=RGBColor(221, 232, 248), line=None)
    add_textbox(slide, x + 0.12, y + 0.04, 2.0, 0.2, title, size=11, bold=True, color=NAVY)

    # search bar
    add_round_rect(slide, x + 0.2, y + 0.42, w - 0.4, 0.22, fill=RGBColor(244, 247, 252), line=RGBColor(205, 214, 230), line_w=1, radius_adj=0.08)

    # cards grid
    cols = 4
    rows = 2
    gap_x = 0.12
    gap_y = 0.12
    card_w = (w - 0.4 - (cols - 1) * gap_x) / cols
    card_h = (h - 0.95 - (rows - 1) * gap_y) / rows

    for r in range(rows):
        for c in range(cols):
            cx = x + 0.2 + c * (card_w + gap_x)
            cy = y + 0.72 + r * (card_h + gap_y)
            add_round_rect(slide, cx, cy, card_w, card_h, fill=RGBColor(248, 250, 255), line=RGBColor(213, 222, 238), line_w=1, radius_adj=0.08)
            add_rect(slide, cx + 0.05, cy + 0.05, card_w - 0.1, 0.25, fill=RGBColor(204, 223, 250), line=None)
            add_rect(slide, cx + 0.05, cy + 0.35, card_w - 0.1, 0.02, fill=RGBColor(222, 230, 243), line=None)
            add_rect(slide, cx + 0.05, cy + 0.42, card_w - 0.1, 0.02, fill=RGBColor(222, 230, 243), line=None)


def slide_tampilan(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(
        slide,
        "Tampilan Antarmuka",
        9,
        subtitle="Desain antarmuka mengusung gaya modern, bersih, dan responsif.",
    )

    _draw_ui_mock(slide, 1.7, 2.2, 3.2, 3.0, "Beranda User")
    _draw_ui_mock(slide, 5.4, 2.2, 3.2, 3.0, "Halaman Belanja")
    _draw_ui_mock(slide, 9.1, 2.2, 3.2, 3.0, "Dashboard Admin")

    add_textbox(slide, 2.15, 5.35, 2.4, 0.35, "Beranda User", size=18, bold=True, color=BLUE, align=PP_ALIGN.CENTER)
    add_textbox(slide, 5.85, 5.35, 2.4, 0.35, "Belanja User", size=18, bold=True, color=BLUE, align=PP_ALIGN.CENTER)
    add_textbox(slide, 9.55, 5.35, 2.4, 0.35, "Dashboard Admin", size=18, bold=True, color=BLUE, align=PP_ALIGN.CENTER)

    add_rect(slide, 10.75, 0.82, 0.45, 0.45, fill=RGBColor(101, 147, 179), line=None)
    add_rect(slide, 11.2, 1.25, 0.58, 0.58, fill=RGBColor(82, 125, 158), line=None)


def slide_kelebihan(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(slide, "Kelebihan Aplikasi", 10)

    summary = (
        "Sleeps menawarkan alur belanja yang sederhana dan efisien untuk user,\n"
        "serta panel pengelolaan yang jelas untuk admin. Struktur kode native PHP\n"
        "mudah dipelajari, database terorganisir, dan fitur inti e-commerce\n"
        "(autentikasi, cart, checkout, order, pesan) sudah tersedia lengkap."
    )
    add_textbox(slide, 4.3, 1.8, 8.4, 1.6, summary, size=18, bold=True, color=TEXT, align=PP_ALIGN.CENTER, line_spacing=1.2)

    add_circle(slide, 1.15, 1.8, 2.3, fill=RGBColor(0, 50, 110), line=RGBColor(34, 57, 84), line_w=1)
    add_textbox(slide, 1.45, 2.68, 1.7, 0.5, "Sleeps", size=28, bold=True, color=LIGHT_BLUE, align=PP_ALIGN.CENTER)

    cards = [
        (2.1, "UI nyaman"),
        (5.4, "Flow checkout\njelas"),
        (8.7, "Struktur data\nrapi"),
        (11.0, "Mudah\ndikembangkan"),
    ]

    for x, label in cards:
        add_circle(slide, x - 1.0, 4.7, 1.45, fill=NAVY, line=WHITE, line_w=2)
        add_textbox(slide, x - 0.63, 5.2, 0.72, 0.3, "✓", size=30, bold=True, color=WHITE, align=PP_ALIGN.CENTER)
        add_textbox(slide, x - 1.35, 6.2, 1.9, 0.6, label, size=16, bold=True, color=TEXT, align=PP_ALIGN.CENTER)


def slide_kekurangan(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    add_standard_header(slide, "Kekurangan Aplikasi", 11)

    text = (
        "Meskipun fungsi utama berjalan dengan baik, masih ada beberapa\n"
        "keterbatasan pada versi saat ini:\n"
        "• Belum terintegrasi payment gateway otomatis.\n"
        "• Notifikasi email / real-time belum tersedia.\n"
        "• Dashboard analitik penjualan masih sederhana.\n"
        "• Validasi keamanan dapat diperkuat (mis. CSRF token).\n\n"
        "Pengembangan berikutnya diarahkan pada integrasi Midtrans,\n"
        "notifikasi transaksi, dan analitik performa toko."
    )
    add_textbox(slide, 0.75, 1.75, 6.1, 4.8, text, size=18, color=TEXT, line_spacing=1.2)

    panel = add_rect(slide, 7.25, 1.6, 5.35, 4.5, fill=WHITE, line=NAVY, line_w=2)
    add_textbox(slide, 7.55, 1.95, 4.7, 0.4, "Rencana Pengembangan", size=24, bold=True, color=BLUE, align=PP_ALIGN.CENTER)
    add_bullets(
        slide,
        7.65,
        2.55,
        4.9,
        3.2,
        [
            "Integrasi payment gateway (Midtrans)",
            "Sistem notifikasi otomatis",
            "Laporan penjualan per periode",
            "Peningkatan hardening keamanan",
            "Optimasi mobile experience",
        ],
        size=16,
    )

    add_rect(slide, 0.35, 6.62, 0.85, 0.85, fill=NAVY, line=None)
    add_rect(slide, 11.7, 5.4, 1.8, 2.1, fill=NAVY, line=None)


def slide_thanks(prs):
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    set_bg(slide)

    add_rect(slide, 11.55, 0, 1.78, 2.5, fill=NAVY, line=None)
    add_rect(slide, 5.75, 1.15, 6.75, 4.8, fill=None, line=NAVY, line_w=2)

    img_path = IMG_DIR / "Guling.jpg"
    if img_path.exists():
        slide.shapes.add_picture(str(img_path), Inches(6.2), Inches(1.5), Inches(5.85), Inches(4.1))

    add_round_rect(slide, 0.8, 0.82, 0.55, 0.55, fill=LIGHT_BLUE, line=None, radius_adj=0.2)
    add_textbox(slide, 1.45, 0.9, 2.6, 0.35, "Sleeps", size=26, bold=True, color=LIGHT_BLUE)

    add_textbox(slide, 0.75, 2.4, 4.7, 0.45, "Terima kasih atas perhatian Anda", size=20, color=TEXT)
    add_textbox(slide, 0.75, 2.85, 4.7, 0.75, "TERIMA KASIH", size=54, bold=True, color=LIGHT_BLUE)

    add_textbox(
        slide,
        0.75,
        4.05,
        4.6,
        1.2,
        "Project Sleeps siap dikembangkan\nlebih lanjut menuju sistem produksi.",
        size=18,
        color=MUTED,
        line_spacing=1.2,
    )

    add_rect(slide, 5.62, 6.18, 0.58, 0.58, fill=NAVY, line=None)
    add_rect(slide, 0.5, 7.0, 12.9, 0.02, fill=TEXT, line=None)


# -----------------------------
# Build deck
# -----------------------------
def build_deck():
    prs = Presentation()
    prs.slide_width = Inches(SLIDE_W)
    prs.slide_height = Inches(SLIDE_H)

    slide_cover(prs)
    slide_latar_belakang(prs)
    slide_tujuan(prs)
    slide_teknologi(prs)
    slide_database(prs)
    slide_fitur_akun(prs)
    slide_alur_user(prs)
    slide_alur_admin(prs)
    slide_crud(prs)
    slide_tampilan(prs)
    slide_kelebihan(prs)
    slide_kekurangan(prs)
    slide_thanks(prs)

    prs.save(OUT)
    print(f"PPT created: {OUT}")


if __name__ == "__main__":
    build_deck()
