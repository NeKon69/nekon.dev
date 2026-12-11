def parse_accept_languages(header):
    """Turn an Accept-Language header into a prioritized list of language codes.

    Mirrors the original behaviour exactly:
      - split on "," then on ";"  ->  [["de-DE"], ["de", "q=0.9"], ["en", "q=0.8"]]
      - sort by q-value descending (entries without a q score 1)
      - if any q-value is malformed (float() fails), fall back to ["en"]

    Returns a list like ["de-DE", "de", "en"]. An absent/empty header yields
    ["en"].
    """
    langs_weighted: list[list[str]] = (
        [language.split(";") for language in header.split(",")] if header else [["en"]]
    )
    try:
        langs_weighted.sort(
            key=lambda x: float(x[1][x[1].find("=") + 1 :]) if len(x) > 1 else 1,
            reverse=True,
        )
    except ValueError:
        langs_weighted = [["en"]]

    langs = [lang[0].strip(" ") for lang in langs_weighted]
    # Drop empty codes (e.g. a trailing comma); fall back to English only if
    # nothing valid survived.
    return [lang for lang in langs if lang] or ["en"]
