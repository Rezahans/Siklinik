# Simple rule-based screening or external API call stub

def screening_text(text: str):
    text = text.lower()
    if 'sesak' in text or 'sakit kepala parah' in text or 'pingsan' in text:
        return {'triage': 'urgent', 'advice': 'Silakan datang segera ke IGD', 'score': 0.95}
    return {'triage': 'normal', 'advice': 'Silakan booking jadwal temu dokter umum', 'score': 0.2}
