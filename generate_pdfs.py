#!/usr/bin/env python3
"""Generate 3 PDF booklets from the IlkYardimApp JSON data files."""

import json
import os
import re

from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm, cm
from reportlab.lib.colors import HexColor, white, black, Color
from reportlab.pdfgen import canvas
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, PageBreak,
    Table, TableStyle, Frame, PageTemplate, BaseDocTemplate,
    KeepTogether
)
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.enums import TA_CENTER, TA_LEFT, TA_JUSTIFY, TA_RIGHT

# Register fonts
pdfmetrics.registerFont(TTFont('Arial', '/System/Library/Fonts/Supplemental/Arial.ttf'))
pdfmetrics.registerFont(TTFont('Arial-Bold', '/System/Library/Fonts/Supplemental/Arial Bold.ttf'))

# Paths
BASE = '/Users/cemkayaalp/Desktop/ClaudeProjeler/IlkYardımApp/IlkYardimApp/Resources'
DESKTOP = '/Users/cemkayaalp/Desktop'

FOOTER_TEXT = u"\u00a9 2026 \u0130lk Yard\u0131m App"

# Emoji replacements for characters that may not render in Arial
EMOJI_REPLACEMENTS = {
    '\u2764\ufe0f\u200d\U0001fa79': '[Kalp]',  # ❤️‍🩹
    '\U0001fa79': '[Yara]',
    '\U0001fac0': '[Kalp]',  # 🫀
    '\U0001f9e0': '[Beyin]',
    '\u2620\ufe0f': '[Tehlike]',
    '\u2620': '[Tehlike]',
    '\U0001f3e5': '[Hastane]',
    '\U0001f691': '[Ambulans]',
    '\u26a1': '[Elektrik]',
    '\U0001f4a8': '[Hava]',
    '\U0001fa78': '[Kan]',
    '\U0001f9b4': '[Kemik]',
    '\U0001f40d': '[Yilan]',
    '\U0001f525': '[Ates]',
    '\U0001f441\ufe0f': '[Goz]',
    '\U0001f441': '[Goz]',
    '\U0001f30a': '[Su]',
    '\U0001f915': '[Yarali]',
    '\u2b50': '[Yildiz]',
}


def clean_text(text):
    """Replace emojis that won't render in Arial with text equivalents, handle special chars."""
    if not text:
        return ''
    # Replace known emojis
    for emoji, replacement in EMOJI_REPLACEMENTS.items():
        text = text.replace(emoji, replacement)
    # Replace remaining emojis/surrogate chars that might cause issues
    # Keep: bullet, arrow, warning sign, check/cross marks
    # Warning sign (⚠️) - keep the base char, remove variation selector
    text = text.replace('\ufe0f', '')  # Remove variation selectors
    text = text.replace('\u200d', '')  # Remove zero-width joiner
    # Replace specific emoji that still remain
    result = []
    for ch in text:
        cp = ord(ch)
        if cp > 0xFFFF and ch not in '':
            # Supplementary plane character (likely emoji)
            result.append('')
        else:
            result.append(ch)
    return ''.join(result)


def escape_xml(text):
    """Escape XML special characters for Paragraph rendering."""
    text = text.replace('&', '&amp;')
    text = text.replace('<', '&lt;')
    text = text.replace('>', '&gt;')
    return text


def text_to_paragraphs(text, style):
    """Convert text with \n to a list of Paragraph objects."""
    text = clean_text(text)
    text = escape_xml(text)
    lines = text.split('\n')
    elements = []
    for line in lines:
        line = line.strip()
        if line == '':
            elements.append(Spacer(1, 3 * mm))
        else:
            elements.append(Paragraph(line, style))
    return elements


class FooterDocTemplate(BaseDocTemplate):
    """Document template with footer on every page."""
    def __init__(self, filename, footer_text=FOOTER_TEXT, **kwargs):
        self.footer_text = footer_text
        super().__init__(filename, **kwargs)

    def afterPage(self):
        """Draw footer on every page."""
        c = self.canv
        c.saveState()
        c.setFont('Arial', 8)
        c.setFillColor(HexColor('#666666'))
        c.drawCentredString(A4[0] / 2, 15 * mm, self.footer_text)
        # Page number
        c.drawRightString(A4[0] - 20 * mm, 15 * mm, f"Sayfa {c.getPageNumber()}")
        c.restoreState()


def create_styles():
    """Create paragraph styles."""
    styles = {}
    styles['title'] = ParagraphStyle(
        'Title',
        fontName='Arial-Bold',
        fontSize=28,
        leading=34,
        alignment=TA_CENTER,
        spaceAfter=10 * mm,
        textColor=HexColor('#1a1a3e'),
    )
    styles['subtitle'] = ParagraphStyle(
        'Subtitle',
        fontName='Arial',
        fontSize=16,
        leading=20,
        alignment=TA_CENTER,
        spaceAfter=5 * mm,
        textColor=HexColor('#555555'),
    )
    styles['heading'] = ParagraphStyle(
        'Heading',
        fontName='Arial-Bold',
        fontSize=16,
        leading=20,
        spaceAfter=4 * mm,
        spaceBefore=6 * mm,
        textColor=HexColor('#1a1a3e'),
    )
    styles['subheading'] = ParagraphStyle(
        'SubHeading',
        fontName='Arial-Bold',
        fontSize=13,
        leading=17,
        spaceAfter=3 * mm,
        spaceBefore=4 * mm,
        textColor=HexColor('#2c3e50'),
    )
    styles['body'] = ParagraphStyle(
        'Body',
        fontName='Arial',
        fontSize=10,
        leading=14,
        spaceAfter=2 * mm,
        textColor=HexColor('#333333'),
    )
    styles['body_small'] = ParagraphStyle(
        'BodySmall',
        fontName='Arial',
        fontSize=9,
        leading=12,
        spaceAfter=1.5 * mm,
        textColor=HexColor('#333333'),
    )
    styles['category'] = ParagraphStyle(
        'Category',
        fontName='Arial-Bold',
        fontSize=11,
        leading=14,
        spaceAfter=2 * mm,
        textColor=HexColor('#7f8c8d'),
    )
    styles['question'] = ParagraphStyle(
        'Question',
        fontName='Arial-Bold',
        fontSize=11,
        leading=15,
        spaceAfter=3 * mm,
        textColor=HexColor('#2c3e50'),
    )
    styles['option'] = ParagraphStyle(
        'Option',
        fontName='Arial',
        fontSize=10,
        leading=14,
        spaceAfter=1.5 * mm,
        leftIndent=10 * mm,
        textColor=HexColor('#333333'),
    )
    styles['answer_key'] = ParagraphStyle(
        'AnswerKey',
        fontName='Arial',
        fontSize=9,
        leading=12,
        textColor=HexColor('#333333'),
    )
    styles['card_front'] = ParagraphStyle(
        'CardFront',
        fontName='Arial-Bold',
        fontSize=11,
        leading=15,
        spaceAfter=2 * mm,
        textColor=HexColor('#2c3e50'),
    )
    styles['card_back'] = ParagraphStyle(
        'CardBack',
        fontName='Arial',
        fontSize=10,
        leading=14,
        spaceAfter=2 * mm,
        textColor=HexColor('#333333'),
    )
    styles['category_header'] = ParagraphStyle(
        'CategoryHeader',
        fontName='Arial-Bold',
        fontSize=18,
        leading=22,
        spaceAfter=6 * mm,
        spaceBefore=4 * mm,
        textColor=HexColor('#1a1a3e'),
        alignment=TA_CENTER,
    )
    return styles


def build_title_page(title, subtitle, color='#1a1a3e'):
    """Create title page elements."""
    elements = []
    elements.append(Spacer(1, 60 * mm))

    title_style = ParagraphStyle(
        'TitlePage',
        fontName='Arial-Bold',
        fontSize=30,
        leading=38,
        alignment=TA_CENTER,
        textColor=HexColor(color),
    )
    elements.append(Paragraph(escape_xml(clean_text(title)), title_style))
    elements.append(Spacer(1, 15 * mm))

    subtitle_style = ParagraphStyle(
        'SubtitlePage',
        fontName='Arial',
        fontSize=16,
        leading=22,
        alignment=TA_CENTER,
        textColor=HexColor('#555555'),
    )
    elements.append(Paragraph(escape_xml(clean_text(subtitle)), subtitle_style))
    elements.append(Spacer(1, 10 * mm))

    # Decorative line
    line_style = ParagraphStyle(
        'Line',
        fontName='Arial',
        fontSize=14,
        alignment=TA_CENTER,
        textColor=HexColor('#cccccc'),
    )
    elements.append(Paragraph('_' * 40, line_style))
    elements.append(Spacer(1, 20 * mm))

    date_style = ParagraphStyle(
        'Date',
        fontName='Arial',
        fontSize=11,
        alignment=TA_CENTER,
        textColor=HexColor('#888888'),
    )
    elements.append(Paragraph('2026', date_style))
    elements.append(PageBreak())
    return elements


def generate_questions_pdf():
    """Generate the questions booklet PDF."""
    print("Generating Soru Kitapcigi...")
    with open(os.path.join(BASE, 'questions.json'), 'r', encoding='utf-8') as f:
        questions = json.load(f)

    styles = create_styles()
    output_path = os.path.join(DESKTOP, 'IlkYardim_Soru_Kitapcigi.pdf')

    doc = FooterDocTemplate(
        output_path,
        pagesize=A4,
        leftMargin=20 * mm,
        rightMargin=20 * mm,
        topMargin=20 * mm,
        bottomMargin=25 * mm,
    )

    frame = Frame(
        doc.leftMargin, doc.bottomMargin,
        doc.width, doc.height,
        id='normal'
    )
    template = PageTemplate(id='main', frames=frame)
    doc.addPageTemplates([template])

    elements = []

    # Title page
    elements.extend(build_title_page(
        u'\u0130LK YARDIM SORU K\u0130TAP\xc7I\u011eI',
        u'130 \xc7oktan Se\xe7meli Soru'
    ))

    # Questions
    current_category = None
    for q in questions:
        q_elements = []
        cat = q.get('category', '')
        if cat != current_category:
            current_category = cat
            q_elements.append(Spacer(1, 4 * mm))
            cat_style = ParagraphStyle(
                'CatDivider',
                fontName='Arial-Bold',
                fontSize=14,
                leading=18,
                spaceBefore=4 * mm,
                spaceAfter=4 * mm,
                textColor=HexColor('#1a1a3e'),
                borderColor=HexColor('#1a1a3e'),
                borderWidth=0.5,
                borderPadding=3 * mm,
            )
            q_elements.append(Paragraph(escape_xml(clean_text(cat)), cat_style))
            q_elements.append(Spacer(1, 2 * mm))

        # Question number and text
        q_num = q['id']
        q_text = f"<b>Soru {q_num}:</b> {escape_xml(clean_text(q['question']))}"
        q_elements.append(Paragraph(q_text, styles['question']))

        # Options
        for letter in ['A', 'B', 'C', 'D']:
            opt_text = q.get(f'option{letter}', '')
            opt_text = escape_xml(clean_text(opt_text))
            q_elements.append(Paragraph(f"<b>{letter})</b> {opt_text}", styles['option']))

        q_elements.append(Spacer(1, 4 * mm))

        # Separator line
        sep_style = ParagraphStyle('Sep', fontName='Arial', fontSize=6,
                                    textColor=HexColor('#dddddd'), alignment=TA_CENTER)
        q_elements.append(Paragraph('_' * 80, sep_style))
        q_elements.append(Spacer(1, 2 * mm))

        elements.append(KeepTogether(q_elements))

    # Answer key
    elements.append(PageBreak())
    answer_title = ParagraphStyle(
        'AnswerTitle',
        fontName='Arial-Bold',
        fontSize=20,
        leading=26,
        alignment=TA_CENTER,
        spaceAfter=8 * mm,
        textColor=HexColor('#1a1a3e'),
    )
    elements.append(Paragraph('CEVAP ANAHTARI', answer_title))
    elements.append(Spacer(1, 5 * mm))

    # Build answer grid - 5 columns
    cols = 5
    answer_data = []
    row = []
    for q in questions:
        cell = f"{q['id']:>3}. {q['correctAnswer']}"
        row.append(cell)
        if len(row) == cols:
            answer_data.append(row)
            row = []
    if row:
        while len(row) < cols:
            row.append('')
        answer_data.append(row)

    col_width = (A4[0] - 40 * mm) / cols
    table = Table(answer_data, colWidths=[col_width] * cols)
    table.setStyle(TableStyle([
        ('FONTNAME', (0, 0), (-1, -1), 'Arial'),
        ('FONTSIZE', (0, 0), (-1, -1), 10),
        ('LEADING', (0, 0), (-1, -1), 16),
        ('TEXTCOLOR', (0, 0), (-1, -1), HexColor('#333333')),
        ('ALIGN', (0, 0), (-1, -1), 'LEFT'),
        ('VALIGN', (0, 0), (-1, -1), 'MIDDLE'),
        ('GRID', (0, 0), (-1, -1), 0.3, HexColor('#cccccc')),
        ('BACKGROUND', (0, 0), (-1, -1), HexColor('#f8f8f8')),
        ('TOPPADDING', (0, 0), (-1, -1), 3),
        ('BOTTOMPADDING', (0, 0), (-1, -1), 3),
        ('LEFTPADDING', (0, 0), (-1, -1), 8),
    ]))
    elements.append(table)

    doc.build(elements)
    print(f"  -> {output_path} ({len(questions)} questions)")


def generate_summaries_pdf():
    """Generate the summaries booklet PDF."""
    print("Generating Ozet Kitapcigi...")
    with open(os.path.join(BASE, 'summaries.json'), 'r', encoding='utf-8') as f:
        summaries = json.load(f)

    styles = create_styles()
    output_path = os.path.join(DESKTOP, 'IlkYardim_Ozet_Kitapcigi.pdf')

    doc = FooterDocTemplate(
        output_path,
        pagesize=A4,
        leftMargin=20 * mm,
        rightMargin=20 * mm,
        topMargin=20 * mm,
        bottomMargin=25 * mm,
    )

    frame = Frame(
        doc.leftMargin, doc.bottomMargin,
        doc.width, doc.height,
        id='normal'
    )
    template = PageTemplate(id='main', frames=frame)
    doc.addPageTemplates([template])

    elements = []

    # Title page
    elements.extend(build_title_page(
        u'\u0130LK YARDIM \xd6ZET K\u0130TAP\xc7I\u011eI',
        u'15 Konu \xd6zeti'
    ))

    # Table of contents
    toc_title = ParagraphStyle(
        'TOCTitle',
        fontName='Arial-Bold',
        fontSize=18,
        leading=24,
        alignment=TA_CENTER,
        spaceAfter=8 * mm,
        textColor=HexColor('#1a1a3e'),
    )
    elements.append(Paragraph(u'\u0130\xc7\u0130NDEK\u0130LER', toc_title))
    elements.append(Spacer(1, 5 * mm))

    toc_style = ParagraphStyle(
        'TOC',
        fontName='Arial',
        fontSize=12,
        leading=20,
        textColor=HexColor('#333333'),
    )
    for s in summaries:
        icon = clean_text(s.get('icon', ''))
        title = clean_text(s['title'])
        elements.append(Paragraph(f"{s['id']}. {escape_xml(title)}", toc_style))

    elements.append(PageBreak())

    # Summaries
    for s in summaries:
        icon = clean_text(s.get('icon', ''))
        title = clean_text(s['title'])
        body = s['body']

        # Heading
        heading_style = ParagraphStyle(
            'SummaryHeading',
            fontName='Arial-Bold',
            fontSize=17,
            leading=22,
            spaceAfter=5 * mm,
            spaceBefore=2 * mm,
            textColor=HexColor(s.get('color', '#1a1a3e')),
        )
        elements.append(Paragraph(f"{s['id']}. {escape_xml(title)}", heading_style))

        # Separator
        sep_style = ParagraphStyle('Sep2', fontName='Arial', fontSize=4,
                                    textColor=HexColor(s.get('color', '#cccccc')))
        elements.append(Paragraph('_' * 100, sep_style))
        elements.append(Spacer(1, 3 * mm))

        # Body text with newline handling
        body_paras = text_to_paragraphs(body, styles['body'])
        elements.extend(body_paras)

        elements.append(Spacer(1, 5 * mm))
        elements.append(PageBreak())

    doc.build(elements)
    print(f"  -> {output_path} ({len(summaries)} summaries)")


def generate_flashcards_pdf():
    """Generate the flashcards booklet PDF."""
    print("Generating Kart Kitapcigi...")
    with open(os.path.join(BASE, 'flashcards.json'), 'r', encoding='utf-8') as f:
        flashcards = json.load(f)

    styles = create_styles()
    output_path = os.path.join(DESKTOP, 'IlkYardim_Kart_Kitapcigi.pdf')

    doc = FooterDocTemplate(
        output_path,
        pagesize=A4,
        leftMargin=20 * mm,
        rightMargin=20 * mm,
        topMargin=20 * mm,
        bottomMargin=25 * mm,
    )

    frame = Frame(
        doc.leftMargin, doc.bottomMargin,
        doc.width, doc.height,
        id='normal'
    )
    template = PageTemplate(id='main', frames=frame)
    doc.addPageTemplates([template])

    elements = []

    # Title page
    elements.extend(build_title_page(
        u'\u0130LK YARDIM KART K\u0130TAP\xc7I\u011eI',
        u'179 Bilgi Kart\u0131'
    ))

    # Group by category
    categories = {}
    for card in flashcards:
        cat = card.get('category', 'Diger')
        if cat not in categories:
            categories[cat] = []
        categories[cat].append(card)

    # Table of contents
    toc_title = ParagraphStyle(
        'TOCTitle',
        fontName='Arial-Bold',
        fontSize=18,
        leading=24,
        alignment=TA_CENTER,
        spaceAfter=8 * mm,
        textColor=HexColor('#1a1a3e'),
    )
    elements.append(Paragraph(u'KATEGOR\u0130LER', toc_title))
    elements.append(Spacer(1, 5 * mm))

    toc_style = ParagraphStyle(
        'TOC',
        fontName='Arial',
        fontSize=12,
        leading=22,
        textColor=HexColor('#333333'),
    )
    for cat_name, cards in categories.items():
        elements.append(Paragraph(
            f"{escape_xml(clean_text(cat_name))} ({len(cards)} kart)",
            toc_style
        ))

    elements.append(PageBreak())

    # Cards grouped by category
    for cat_name, cards in categories.items():
        # Category header
        color = cards[0].get('color', '#1a1a3e')
        cat_header_style = ParagraphStyle(
            'CatHeader',
            fontName='Arial-Bold',
            fontSize=20,
            leading=26,
            alignment=TA_CENTER,
            spaceAfter=3 * mm,
            spaceBefore=2 * mm,
            textColor=HexColor(color),
        )
        elements.append(Paragraph(escape_xml(clean_text(cat_name)), cat_header_style))

        count_style = ParagraphStyle(
            'CatCount',
            fontName='Arial',
            fontSize=11,
            alignment=TA_CENTER,
            spaceAfter=6 * mm,
            textColor=HexColor('#888888'),
        )
        elements.append(Paragraph(f"{len(cards)} kart", count_style))

        sep_style = ParagraphStyle('Sep3', fontName='Arial', fontSize=4,
                                    textColor=HexColor(color))
        elements.append(Paragraph('_' * 100, sep_style))
        elements.append(Spacer(1, 4 * mm))

        for card in cards:
            card_elements = []
            # Card number
            num_style = ParagraphStyle(
                'CardNum',
                fontName='Arial-Bold',
                fontSize=9,
                textColor=HexColor('#999999'),
                spaceAfter=1 * mm,
            )
            card_elements.append(Paragraph(f"Kart #{card['id']}", num_style))

            # Front (question)
            front_text = escape_xml(clean_text(card['front']))
            card_elements.append(Paragraph(f"<b>{front_text}</b>", styles['card_front']))

            # Back (answer)
            back_text = card['back']
            back_paras = text_to_paragraphs(back_text, styles['card_back'])
            card_elements.extend(back_paras)

            card_elements.append(Spacer(1, 3 * mm))

            # Light separator
            light_sep = ParagraphStyle('LightSep', fontName='Arial', fontSize=4,
                                        textColor=HexColor('#eeeeee'), alignment=TA_CENTER)
            card_elements.append(Paragraph('_' * 80, light_sep))
            card_elements.append(Spacer(1, 2 * mm))

            elements.append(KeepTogether(card_elements))

        elements.append(PageBreak())

    doc.build(elements)
    print(f"  -> {output_path} ({len(flashcards)} flashcards)")


if __name__ == '__main__':
    generate_questions_pdf()
    generate_summaries_pdf()
    generate_flashcards_pdf()
    print("\nAll 3 PDFs generated successfully!")
