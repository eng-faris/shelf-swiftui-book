#!/usr/bin/env python3
"""Writes ext/ch35/Shelf/Localizable.xcstrings (English source + Arabic) from the table below.
The Arabic text is written by the book's author team and should be reviewed by a native reader before release.
Usage: python3 scripts/make_catalog.py"""
import json, pathlib

AR = {
    # tabs, titles, buttons
    "Shelf": "الرف", "Stats": "الإحصاءات", "Settings": "الإعدادات", "Discover": "اكتشاف",
    "Add": "إضافة", "Import": "استيراد", "Done": "تم", "OK": "حسنًا", "Cancel": "إلغاء", "Save": "حفظ", "Delete": "حذف",
    "Finish": "إنهاء", "Start over": "البدء من جديد", "Add 10 pages": "إضافة 10 صفحات", "Log 10 pages": "تسجيل 10 صفحات",
    "Mark as finished": "وضع علامة «مكتمل»", "Show as list": "عرض كقائمة", "Show as grid": "عرض كشبكة",
    "New Book": "كتاب جديد", "Try again": "حاول مجددًا",
    # form labels and sections
    "Book": "الكتاب", "Title": "العنوان", "Author": "المؤلف", "Length": "الطول", "Pages": "الصفحات",
    "Pages: %lld": "الصفحات: %lld", "Pages read: %lld": "الصفحات المقروءة: %lld",
    "Progress": "التقدّم", "Status": "الحالة", "Reading log": "سجل القراءة", "No sessions yet.": "لا توجد جلسات بعد.",
    # statuses
    "Reading": "قيد القراءة", "Unread": "لم يُقرأ", "Finished": "مكتمل",
    # stats
    "Books by status": "الكتب حسب الحالة", "Totals": "الإجماليات", "Pages read": "الصفحات المقروءة",
    "Progress by book": "التقدّم حسب الكتاب", "Percent read": "نسبة القراءة", "Pages per day": "الصفحات في اليوم", "Day": "اليوم",
    # backup, discover
    "Backup": "النسخ الاحتياطي", "Export books": "تصدير الكتب", "Import books": "استيراد الكتب",
    "Importing skips books that are already on your shelf (same title and author).": "يتخطى الاستيراد الكتب الموجودة على رفّك (العنوان والمؤلف نفسهما).",
    "Shelf backup": "نسخة احتياطية من الرف",
    "Loading books…": "جارٍ تحميل الكتب…", "Couldn't load books": "تعذّر تحميل الكتب", "On your shelf": "على رفّك",
    "Add %@": "إضافة %@",
    # errors
    "You appear to be offline. Check your connection and try again.": "يبدو أنك غير متصل بالإنترنت. تحقق من اتصالك وحاول مجددًا.",
    "The server answered with an error (%lld).": "ردّ الخادم بخطأ (%lld).",
    "The server's answer was not understood.": "لم يتمكن التطبيق من فهم ردّ الخادم.",
    "The books could not be read from the server's answer.": "تعذّرت قراءة الكتب من ردّ الخادم.",
    "This file is not a Shelf backup.": "هذا الملف ليس نسخة احتياطية من Shelf.",
    "This backup was made by a newer version of Shelf (file version %lld).": "أُنشئت هذه النسخة بإصدار أحدث من Shelf (إصدار الملف %lld).",
    # accessibility and composed strings
    "Reading position": "موضع القراءة",
    "%lld of %@": "%lld من %@",
    "%@, by %@": "%1$@، تأليف %2$@",
    "%@, %lld of %@": "%1$@، %2$lld من %3$@",
    "%@: %lld percent": "%1$@: %2$lld بالمئة",
}

# Keys that chapter 36 adds. The catalog of chapter 36 has these plus everything above.
EXTRA = {
    "Appearance": "المظهر", "Theme": "السمة", "System": "النظام", "Light": "فاتح", "Dark": "داكن",
    "Library": "المكتبة", "Layout": "شكل العرض", "List": "قائمة", "Grid": "شبكة",
    "Goal": "الهدف", "Daily goal: %lld": "الهدف اليومي: %lld", "Days goal met": "أيام تحقيق الهدف",
    "Pages to read each day. The Stats tab shows it as a dashed line.": "عدد الصفحات المطلوب قراءتها كل يوم. يعرضه تبويب الإحصاءات كخط متقطع.",
}

def unit(text): return {"stringUnit": {"state": "translated", "value": text}}
def plural(forms): return {"variations": {"plural": {k: unit(v) for k, v in forms.items()}}}

def build(table):
    strings = {k: {"localizations": {"ar": unit(v)}} for k, v in table.items()}
    strings["%lld pages"] = {"localizations": {
        "en": plural({"one": "%lld page", "other": "%lld pages"}),
        "ar": plural({"zero": "لا صفحات", "one": "صفحة واحدة", "two": "صفحتان",
                      "few": "%lld صفحات", "many": "%lld صفحة", "other": "%lld صفحة"})}}
    strings["Added %lld books"] = {"localizations": {
        "en": plural({"one": "Added %lld book.", "other": "Added %lld books."}),
        "ar": plural({"zero": "لم تُضف أي كتب.", "one": "أُضيف كتاب واحد.", "two": "أُضيف كتابان.",
                      "few": "أُضيفت %lld كتب.", "many": "أُضيف %lld كتابًا.", "other": "أُضيف %lld كتاب."})}}
    return {"sourceLanguage": "en", "strings": dict(sorted(strings.items())), "version": "1.0"}

root = pathlib.Path(__file__).resolve().parent.parent
for step, table in (("ch35", AR), ("ch36", {**AR, **EXTRA})):
    out = root / f"ext/{step}/Shelf/Localizable.xcstrings"
    out.parent.mkdir(parents=True, exist_ok=True)
    catalog = build(table)
    out.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n")
    print(f"wrote {out.relative_to(root)} with {len(catalog['strings'])} keys")
