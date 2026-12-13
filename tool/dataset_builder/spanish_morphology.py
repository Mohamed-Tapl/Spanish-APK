import re
import unicodedata

PRONOUNS = [
    "yo",
    "tú",
    "él/ella/ud.",
    "nosotros",
    "vosotros",
    "ellos/ellas/uds.",
]

# Feminine singular nouns taking "el" because they begin with stressed /a/
FEMININE_EL_NOUNS = {
    "agua",
    "águila",
    "alma",
    "arma",
    "aula",
    "área",
    "hambre",
    "hacha",
    "hada",
    "alza",
    "alba",
    "arpa",
    "asma",
    "haba",
    "ansa",
    "acta",
    "ala",
    "ama",
    "ancla",
    "ansia",
    "arca",
    "ave",
}


def strip_accents(text: str) -> str:
    nfkd = unicodedata.normalize("NFKD", text)
    return "".join(c for c in nfkd if not unicodedata.combining(c))


def normalize_spanish(text: str) -> str:
    return strip_accents(text.strip().lower())


def infer_article_and_gender(spanish: str, pos: str, explicit_gender=None):
    if pos != "noun":
        return None, None
    s = spanish.strip().lower()
    base = s.split()[0]
    g = explicit_gender
    if g not in ("m", "f"):
        if base in FEMININE_EL_NOUNS:
            g = "f"
        elif base.endswith(("ción", "sión", "dad", "tad", "tud", "umbre", "ie", "ez", "eza", "cia", "sia", "triz")):
            g = "f"
        elif base.endswith(("ma", "pa", "ta")) and base in {
            "problema", "tema", "sistema", "programa", "idioma", "clima",
            "drama", "poema", "diploma", "esquema", "dilema", "panorama",
            "síntoma", "mapa", "planeta", "cometa", "día", "sofá", "tranvía",
        }:
            g = "m"
        elif base.endswith(("a", "á")):
            g = "f"
        elif base.endswith(("o", "ó", "or", "aje", "án", "ón", "ín", "l", "r", "n", "s", "z")):
            g = "m"
        else:
            g = "m"

    if base in FEMININE_EL_NOUNS:
        return "el", "f"
    return ("el" if g == "m" else "la"), g


# ---------------------------------------------------------------------------
# Spanish Phonological IPA Transcriber
# ---------------------------------------------------------------------------
_ACCENTED_VOWELS = set("áéíóúÁÉÍÓÚ")
_STRONG_VOWELS = set("aeoáéóíúAEOÁÉÓÍÚ")
_WEAK_VOWELS = set("iuüIUÜ")
_VOWELS = set("aeiouáéíóúüAEIOUÁÉÍÓÚÜ")
_UNACCENT_MAP = str.maketrans("áéíóúÁÉÍÓÚ", "aeiouAEIOU")


def _transcribe_single_word(word: str) -> str:
    w = re.sub(r"[^a-záéíóúüñ]", "", word.lower())
    if not w:
        return ""
    tokens = []
    i = 0
    n = len(w)
    while i < n:
        ch = w[i]
        nxt = w[i + 1] if i + 1 < n else ""
        nxt2 = w[i + 2] if i + 2 < n else ""
        prev = w[i - 1] if i > 0 else ""

        if ch in _VOWELS:
            tokens.append((ch, True))
            i += 1
            continue

        # Digraphs
        if ch == "c" and nxt == "h":
            tokens.append(("tʃ", False))
            i += 2
            continue
        if ch == "l" and nxt == "l":
            tokens.append(("ʝ", False))
            i += 2
            continue
        if ch == "r" and nxt == "r":
            tokens.append(("r", False))
            i += 2
            continue
        if ch == "q" and nxt == "u":
            tokens.append(("k", False))
            i += 2
            continue
        if ch == "g" and nxt == "u" and nxt2 in ("e", "i", "é", "í"):
            tokens.append(("ɣ" if prev in _VOWELS else "ɡ", False))
            i += 2
            continue
        if ch == "g" and nxt == "u" and nxt2 in ("a", "o", "á", "ó"):
            tokens.append(("ɣw" if prev in _VOWELS else "ɡw", False))
            i += 2
            continue

        if ch == "c":
            if nxt in ("e", "i", "é", "í"):
                tokens.append(("θ", False))
            else:
                tokens.append(("k", False))
        elif ch == "z":
            tokens.append(("θ", False))
        elif ch == "g":
            if nxt in ("e", "i", "é", "í"):
                tokens.append(("x", False))
            else:
                tokens.append(("ɣ" if prev in _VOWELS else "ɡ", False))
        elif ch == "j":
            tokens.append(("x", False))
        elif ch == "h":
            pass  # silent
        elif ch == "ñ":
            tokens.append(("ɲ", False))
        elif ch in ("b", "v"):
            tokens.append(("β" if (prev in _VOWELS and i > 0) else "b", False))
        elif ch == "d":
            tokens.append(("ð" if (prev in _VOWELS or i == n - 1) and i > 0 else "d", False))
        elif ch == "r":
            if i == 0 or prev in ("n", "l", "s"):
                tokens.append(("r", False))
            else:
                tokens.append(("ɾ", False))
        elif ch == "x":
            tokens.append(("ks", False))
        elif ch == "y":
            if i == n - 1 or nxt not in _VOWELS:
                tokens.append(("i", True))
            else:
                tokens.append(("ʝ", False))
        elif ch == "w":
            tokens.append(("w", False))
        else:
            tokens.append((ch, False))
        i += 1

    # Group into syllables around vowel nuclei (joining diphthongs)
    vowel_groups = []
    idx = 0
    while idx < len(tokens):
        if tokens[idx][1]:
            start = idx
            end = idx
            while end + 1 < len(tokens) and tokens[end + 1][1]:
                v1 = tokens[end][0]
                v2 = tokens[end + 1][0]
                if (v1 in _WEAK_VOWELS or v2 in _WEAK_VOWELS) and not (
                    v1 in ("í", "ú") or v2 in ("í", "ú")
                ):
                    end += 1
                else:
                    break
            vowel_groups.append((start, end))
            idx = end + 1
        else:
            idx += 1

    if not vowel_groups:
        return "".join(t[0] for t in tokens)

    # Determine syllable boundaries between vowel nuclei
    syllables = []
    prev_cut = 0
    for g_idx in range(len(vowel_groups) - 1):
        _, v_end = vowel_groups[g_idx]
        next_start, _ = vowel_groups[g_idx + 1]
        c_count = next_start - v_end - 1
        if c_count == 0:
            cut = next_start
        elif c_count == 1:
            cut = v_end + 1
        else:
            cut = v_end + 2
        syllables.append(tokens[prev_cut:cut])
        prev_cut = cut
    syllables.append(tokens[prev_cut:])

    # Determine stressed syllable index
    stressed = None
    for s_idx, syl in enumerate(syllables):
        if any(t[1] and t[0] in _ACCENTED_VOWELS for t in syl):
            stressed = s_idx
            break
    if stressed is None:
        if len(syllables) == 1:
            stressed = 0
        elif w[-1] in set("aeiounNsS") or w.endswith(("a", "e", "i", "o", "u", "n", "s")):
            stressed = max(0, len(syllables) - 2)
        else:
            stressed = len(syllables) - 1

    rendered = []
    for s_idx, syl in enumerate(syllables):
        s_txt = "".join(
            ("j" if t[0] == "i" and any(o[1] and o is not t for o in syl) else
             "w" if t[0] in ("u", "ü") and any(o[1] and o is not t for o in syl) else
             t[0].translate(_UNACCENT_MAP))
            for t in syl
        )
        if s_idx == stressed and len(syllables) > 1:
            rendered.append("ˈ" + s_txt)
        else:
            rendered.append(s_txt)

    return ".".join(rendered).replace(".ˈ", "ˈ")


def spanish_to_ipa(phrase: str) -> str:
    parts = [p for p in re.split(r"\s+", phrase.strip()) if p]
    ipa_parts = [_transcribe_single_word(p) for p in parts]
    ipa_parts = [p for p in ipa_parts if p]
    return "/" + " ".join(ipa_parts) + "/"


# ---------------------------------------------------------------------------
# Spanish Verb Conjugation Engine
# ---------------------------------------------------------------------------
_REFL_PRONOUNS = ["me", "te", "se", "nos", "os", "se"]

_AR_PRES = ["o", "as", "a", "amos", "áis", "an"]
_ER_PRES = ["o", "es", "e", "emos", "éis", "en"]
_IR_PRES = ["o", "es", "e", "imos", "ís", "en"]

_AR_PRET = ["é", "aste", "ó", "amos", "asteis", "aron"]
_ER_IR_PRET = ["í", "iste", "ió", "imos", "isteis", "ieron"]

_AR_IMP = ["aba", "abas", "aba", "ábamos", "abais", "aban"]
_ER_IR_IMP = ["ía", "ías", "ía", "íamos", "íais", "ían"]

_FUT = ["é", "ás", "á", "emos", "éis", "án"]

# Complete irregular verb tables for core irregulars
_EXACT_IRREGULARS = {
    "ser": {
        "present": ["soy", "eres", "es", "somos", "sois", "son"],
        "preterite": ["fui", "fuiste", "fue", "fuimos", "fuisteis", "fueron"],
        "imperfect": ["era", "eras", "era", "éramos", "erais", "eran"],
        "future": ["seré", "serás", "será", "seremos", "seréis", "serán"],
    },
    "estar": {
        "present": ["estoy", "estás", "está", "estamos", "estáis", "están"],
        "preterite": ["estuve", "estuviste", "estuvo", "estuvimos", "estuvisteis", "estuvieron"],
        "imperfect": ["estaba", "estabas", "estaba", "estábamos", "estabais", "estaban"],
        "future": ["estaré", "estarás", "estará", "estaremos", "estaréis", "estarán"],
    },
    "ir": {
        "present": ["voy", "vas", "va", "vamos", "vais", "van"],
        "preterite": ["fui", "fuiste", "fue", "fuimos", "fuisteis", "fueron"],
        "imperfect": ["iba", "ibas", "iba", "íbamos", "ibais", "iban"],
        "future": ["iré", "irás", "irá", "iremos", "iréis", "irán"],
    },
    "haber": {
        "present": ["he", "has", "ha", "hemos", "habéis", "han"],
        "preterite": ["hube", "hubiste", "hubo", "hubimos", "hubisteis", "hubieron"],
        "imperfect": ["había", "habías", "había", "habíamos", "habíais", "habían"],
        "future": ["habré", "habrás", "habrá", "habremos", "habréis", "habrán"],
    },
    "tener": {
        "present": ["tengo", "tienes", "tiene", "tenemos", "tenéis", "tienen"],
        "preterite": ["tuve", "tuviste", "tuvo", "tuvimos", "tuvisteis", "tuvieron"],
        "imperfect": ["tenía", "tenías", "tenía", "teníamos", "teníais", "tenían"],
        "future": ["tendré", "tendrás", "tendrá", "tendremos", "tendréis", "tendrán"],
    },
    "hacer": {
        "present": ["hago", "haces", "hace", "hacemos", "hacéis", "hacen"],
        "preterite": ["hice", "hiciste", "hizo", "hicimos", "hicisteis", "hicieron"],
        "imperfect": ["hacía", "hacías", "hacía", "hacíamos", "hacíais", "hacían"],
        "future": ["haré", "harás", "hará", "haremos", "haréis", "harán"],
    },
    "poder": {
        "present": ["puedo", "puedes", "puede", "podemos", "podéis", "pueden"],
        "preterite": ["pude", "pudiste", "pudo", "pudimos", "pudisteis", "pudieron"],
        "imperfect": ["podía", "podías", "podía", "podíamos", "podíais", "podían"],
        "future": ["podré", "podrás", "podrá", "podremos", "podréis", "podrán"],
    },
    "decir": {
        "present": ["digo", "dices", "dice", "decimos", "decís", "dicen"],
        "preterite": ["dije", "dijiste", "dijo", "dijimos", "dijisteis", "dijeron"],
        "imperfect": ["decía", "decías", "decía", "decíamos", "decíais", "decían"],
        "future": ["diré", "dirás", "dirá", "diremos", "diréis", "dirán"],
    },
    "venir": {
        "present": ["vengo", "vienes", "viene", "venimos", "venís", "vienen"],
        "preterite": ["vine", "viniste", "vino", "vinimos", "vinisteis", "vinieron"],
        "imperfect": ["venía", "venías", "venía", "veníamos", "veníais", "venían"],
        "future": ["vendré", "vendrás", "vendrá", "vendremos", "vendréis", "vendrán"],
    },
    "ver": {
        "present": ["veo", "ves", "ve", "vemos", "veis", "ven"],
        "preterite": ["vi", "viste", "vio", "vimos", "visteis", "vieron"],
        "imperfect": ["veía", "veías", "veía", "veíamos", "veíais", "veían"],
        "future": ["veré", "verás", "verá", "veremos", "veréis", "verán"],
    },
    "dar": {
        "present": ["doy", "das", "da", "damos", "dais", "dan"],
        "preterite": ["di", "diste", "dio", "dimos", "disteis", "dieron"],
        "imperfect": ["daba", "dabas", "daba", "dábamos", "dabais", "daban"],
        "future": ["daré", "darás", "dará", "daremos", "daréis", "darán"],
    },
    "saber": {
        "present": ["sé", "sabes", "sabe", "sabemos", "sabéis", "saben"],
        "preterite": ["supe", "supiste", "supo", "supimos", "supisteis", "supieron"],
        "imperfect": ["sabía", "sabías", "sabía", "sabíamos", "sabíais", "sabían"],
        "future": ["sabré", "sabrás", "sabrá", "sabremos", "sabréis", "sabrán"],
    },
    "querer": {
        "present": ["quiero", "quieres", "quiere", "queremos", "queréis", "quieren"],
        "preterite": ["quise", "quisiste", "quiso", "quisimos", "quisisteis", "quisieron"],
        "imperfect": ["quería", "querías", "quería", "queríamos", "queríais", "querían"],
        "future": ["querré", "querrás", "querrá", "querremos", "querréis", "querrán"],
    },
    "poner": {
        "present": ["pongo", "pones", "pone", "ponemos", "ponéis", "ponen"],
        "preterite": ["puse", "pusiste", "puso", "pusimos", "pusisteis", "pusieron"],
        "imperfect": ["ponía", "ponías", "ponía", "poníamos", "poníais", "ponían"],
        "future": ["pondré", "pondrás", "pondrá", "pondremos", "pondréis", "pondrán"],
    },
    "salir": {
        "present": ["salgo", "sales", "sale", "salimos", "salís", "salen"],
        "preterite": ["salí", "saliste", "salió", "salimos", "salisteis", "salieron"],
        "imperfect": ["salía", "salías", "salía", "salíamos", "salíais", "salían"],
        "future": ["saldré", "saldrás", "saldrá", "saldremos", "saldréis", "saldrán"],
    },
    "traer": {
        "present": ["traigo", "traes", "trae", "traemos", "traéis", "traen"],
        "preterite": ["traje", "trajiste", "trajo", "trajimos", "trajisteis", "trajeron"],
        "imperfect": ["traía", "traías", "traía", "traíamos", "traíais", "traían"],
        "future": ["traeré", "traerás", "traerá", "traeremos", "traeréis", "traerán"],
    },
    "oír": {
        "present": ["oigo", "oyes", "oye", "oímos", "oís", "oyen"],
        "preterite": ["oí", "oíste", "oyó", "oímos", "oísteis", "oyeron"],
        "imperfect": ["oía", "oías", "oía", "oíamos", "oíais", "oían"],
        "future": ["oiré", "oirás", "oirá", "oiremos", "oiréis", "oirán"],
    },
    "caer": {
        "present": ["caigo", "caes", "cae", "caemos", "caéis", "caen"],
        "preterite": ["caí", "caíste", "cayó", "caímos", "caísteis", "cayeron"],
        "imperfect": ["caía", "caías", "caía", "caíamos", "caíais", "caían"],
        "future": ["caeré", "caerás", "caerá", "caeremos", "caeréis", "caerán"],
    },
    "caber": {
        "present": ["quepo", "cabes", "cabe", "cabemos", "cabéis", "caben"],
        "preterite": ["cupe", "cupiste", "cupo", "cupimos", "cupisteis", "cupieron"],
        "imperfect": ["cabía", "cabías", "cabía", "cabíamos", "cabíais", "cabían"],
        "future": ["cabré", "cabrás", "cabrá", "cabremos", "cabréis", "cabrán"],
    },
    "valer": {
        "present": ["valgo", "vales", "vale", "valemos", "valéis", "valen"],
        "preterite": ["valí", "valiste", "valió", "valimos", "valisteis", "valieron"],
        "imperfect": ["valía", "valías", "valía", "valíamos", "valíais", "valían"],
        "future": ["valdré", "valdrás", "valdrá", "valdremos", "valdréis", "valdrán"],
    },
    "andar": {
        "present": ["ando", "andas", "anda", "andamos", "andáis", "andan"],
        "preterite": ["anduve", "anduviste", "anduvo", "anduvimos", "anduvisteis", "anduvieron"],
        "imperfect": ["andaba", "andabas", "andaba", "andábamos", "andabais", "andaban"],
        "future": ["andaré", "andarás", "andará", "andaremos", "andaréis", "andarán"],
    },
    "leer": {
        "present": ["leo", "lees", "lee", "leemos", "leéis", "leen"],
        "preterite": ["leí", "leíste", "leyó", "leímos", "leísteis", "leyeron"],
        "imperfect": ["leía", "leías", "leía", "leíamos", "leíais", "leían"],
        "future": ["leeré", "leerás", "leerá", "leeremos", "leeréis", "leerán"],
    },
    "creer": {
        "present": ["creo", "crees", "cree", "creemos", "creéis", "creen"],
        "preterite": ["creí", "creíste", "creyó", "creímos", "creísteis", "creyeron"],
        "imperfect": ["creía", "creías", "creía", "creíamos", "creíais", "creían"],
        "future": ["creeré", "creerás", "creerá", "creeremos", "creeréis", "creerán"],
    },
    "poseer": {
        "present": ["poseo", "posees", "posee", "poseemos", "poseéis", "poseen"],
        "preterite": ["poseí", "poseíste", "poseyó", "poseímos", "poseísteis", "poseyeron"],
        "imperfect": ["poseía", "poseías", "poseía", "poseíamos", "poseíais", "poseían"],
        "future": ["poseeré", "poseerás", "poseerá", "poseeremos", "poseeréis", "poseerán"],
    },
    "reír": {
        "present": ["río", "ríes", "ríe", "reímos", "reís", "ríen"],
        "preterite": ["reí", "reíste", "rio", "reímos", "reísteis", "rieron"],
        "imperfect": ["reía", "reías", "reía", "reíamos", "reíais", "reían"],
        "future": ["reiré", "reirás", "reirá", "reiremos", "reiréis", "reirán"],
    },
    "sonreír": {
        "present": ["sonrío", "sonríes", "sonríe", "sonreímos", "sonreís", "sonríen"],
        "preterite": ["sonreí", "sonreíste", "sonrio", "sonreímos", "sonreísteis", "sonrieron"],
        "imperfect": ["sonreía", "sonreías", "sonreía", "sonreíamos", "sonreíais", "sonreían"],
        "future": ["sonreiré", "sonreirás", "sonreirá", "sonreiremos", "sonreiréis", "sonreirán"],
    },
    "freír": {
        "present": ["frío", "fríes", "fríe", "freímos", "freís", "fríen"],
        "preterite": ["freí", "freíste", "frio", "freímos", "freísteis", "frieron"],
        "imperfect": ["freía", "freías", "freía", "freíamos", "freíais", "freían"],
        "future": ["freiré", "freirás", "freirá", "freiremos", "freiréis", "freirán"],
    },
    "morir": {
        "present": ["muero", "mueres", "muere", "morimos", "morís", "mueren"],
        "preterite": ["morí", "moriste", "murió", "morimos", "moristeis", "murieron"],
        "imperfect": ["moría", "morías", "moría", "moríamos", "moríais", "morían"],
        "future": ["moriré", "morirás", "morirá", "moriremos", "moriréis", "morirán"],
    },
    "dormir": {
        "present": ["duermo", "duermes", "duerme", "dormimos", "dormís", "duermen"],
        "preterite": ["dormí", "dormiste", "durmió", "dormimos", "dormisteis", "durmieron"],
        "imperfect": ["dormía", "dormías", "dormía", "dormíamos", "dormíais", "dormían"],
        "future": ["dormiré", "dormirás", "dormirá", "dormiremos", "dormiréis", "dormirán"],
    },
    "jugar": {
        "present": ["juego", "juegas", "juega", "jugamos", "jugáis", "juegan"],
        "preterite": ["jugué", "jugaste", "jugó", "jugamos", "jugasteis", "jugaron"],
        "imperfect": ["jugaba", "jugabas", "jugaba", "jugábamos", "jugabais", "jugaban"],
        "future": ["jugaré", "jugarás", "jugará", "jugaremos", "jugaréis", "jugarán"],
    },
    "seguir": {
        "present": ["sigo", "sigues", "sigue", "seguimos", "seguís", "siguen"],
        "preterite": ["seguí", "seguiste", "siguió", "seguimos", "seguisteis", "siguieron"],
        "imperfect": ["seguía", "seguías", "seguía", "seguíamos", "seguíais", "seguían"],
        "future": ["seguiré", "seguirás", "seguirá", "seguiremos", "seguiréis", "seguirán"],
    },
    "conseguir": {
        "present": ["consigo", "consigues", "consigue", "conseguimos", "conseguís", "consiguen"],
        "preterite": ["conseguí", "conseguiste", "consiguió", "conseguimos", "conseguisteis", "consiguieron"],
        "imperfect": ["conseguía", "conseguías", "conseguía", "conseguíamos", "conseguíais", "conseguían"],
        "future": ["conseguiré", "conseguirás", "conseguirá", "conseguiremos", "conseguiréis", "conseguirán"],
    },
    "perseguir": {
        "present": ["persigo", "persigues", "persigue", "perseguimos", "perseguís", "persiguen"],
        "preterite": ["perseguí", "perseguiste", "persiguió", "perseguimos", "perseguisteis", "persiguieron"],
        "imperfect": ["perseguía", "perseguías", "perseguía", "perseguíamos", "perseguíais", "perseguían"],
        "future": ["perseguiré", "perseguirás", "perseguirá", "perseguiremos", "perseguiréis", "perseguirán"],
    },
    "elegir": {
        "present": ["elijo", "eliges", "elige", "elegimos", "elegís", "eligen"],
        "preterite": ["elegí", "elegiste", "eligió", "elegimos", "elegisteis", "eligieron"],
        "imperfect": ["elegía", "elegías", "elegía", "elegíamos", "elegíais", "elegían"],
        "future": ["elegiré", "elegirás", "elegirá", "elegiremos", "elegiréis", "elegirán"],
    },
    "corregir": {
        "present": ["corrijo", "corriges", "corrige", "corregimos", "corregís", "corrigen"],
        "preterite": ["corregí", "corregiste", "corrigió", "corregimos", "corregisteis", "corrigieron"],
        "imperfect": ["corregía", "corregías", "corregía", "corregíamos", "corregíais", "corregían"],
        "future": ["corregiré", "corregirás", "corregirá", "corregiremos", "corregiréis", "corregirán"],
    },
    "erguir": {
        "present": ["yergo", "yergues", "yergue", "erguimos", "erguís", "yerguen"],
        "preterite": ["erguí", "erguiste", "irguió", "erguimos", "erguisteis", "irguieron"],
        "imperfect": ["erguía", "erguías", "erguía", "erguíamos", "erguíais", "erguían"],
        "future": ["erguiré", "erguirás", "erguirá", "erguiremos", "erguiréis", "erguirán"],
    },
    "adquirir": {
        "present": ["adquiero", "adquieres", "adquiere", "adquirimos", "adquirís", "adquieren"],
        "preterite": ["adquirí", "adquiriste", "adquirió", "adquirimos", "adquiristeis", "adquirieron"],
        "imperfect": ["adquiría", "adquirías", "adquiría", "adquiríamos", "adquiríais", "adquirían"],
        "future": ["adquiriré", "adquirirás", "adquirirá", "adquiriremos", "adquiriréis", "adquirirán"],
    },
    "oler": {
        "present": ["huelo", "hueles", "huele", "olemos", "oléis", "huelen"],
        "preterite": ["olí", "oliste", "olió", "olimos", "olisteis", "olieron"],
        "imperfect": ["olía", "olías", "olía", "olíamos", "olíais", "olían"],
        "future": ["oleré", "olerás", "olerá", "oleremos", "oleréis", "olerán"],
    },
    "errar": {
        "present": ["yerro", "yerras", "yerra", "erramos", "erráis", "yerran"],
        "preterite": ["erré", "erraste", "erró", "erramos", "errasteis", "erraron"],
        "imperfect": ["erraba", "errabas", "erraba", "errábamos", "errabais", "erraban"],
        "future": ["erraré", "errarás", "errará", "erraremos", "erraréis", "errarán"],
    },
}

# Compound irregular prefixes (prefix + base_irregular)
_COMPOUND_BASES = [
    ("mantener", "tener", ""),
    ("obtener", "tener", ""),
    ("contener", "tener", ""),
    ("detener", "tener", ""),
    ("sostener", "tener", ""),
    ("retener", "tener", ""),
    ("entretener", "tener", ""),
    ("suponer", "poner", ""),
    ("proponer", "poner", ""),
    ("disponer", "poner", ""),
    ("imponer", "poner", ""),
    ("exponer", "poner", ""),
    ("componer", "poner", ""),
    ("oponer", "poner", ""),
    ("reponer", "poner", ""),
    ("prevenir", "venir", ""),
    ("convenir", "venir", ""),
    ("intervenir", "venir", ""),
    ("provenir", "venir", ""),
    ("deshacer", "hacer", ""),
    ("rehacer", "hacer", ""),
    ("satisfacer", "hacer", ""),  # handled specifically below too
    ("predecir", "decir", ""),
    ("contradecir", "decir", ""),
    ("bendecir", "decir", ""),
    ("prever", "ver", ""),
    ("devolver", "volver", ""),
    ("envolver", "volver", ""),
    ("resolver", "volver", ""),
    ("disolver", "volver", ""),
    ("atraer", "traer", ""),
    ("distraer", "traer", ""),
    ("extraer", "traer", ""),
    ("contraer", "traer", ""),
    ("recoger", "coger", ""),
    ("escoger", "coger", ""),
    ("proteger", "coger", ""),
    ("sobrevivir", "vivir", ""),
    ("describir", "escribir", ""),
    ("inscribir", "escribir", ""),
    ("prescribir", "escribir", ""),
    ("prohibir", "vivir", ""),
    ("sonreír", "reír", ""),
]

# Stem-changing verb classifications
_E_IE = {
    "pensar", "cerrar", "empezar", "comenzar", "entender", "perder", "querer",
    "sentir", "mentir", "preferir", "divertir", "convertir", "invertir", "advertir",
    "sugerir", "referir", "herir", "arrepentir", "despertar", "sentar", "recomendar",
    "calentar", "encender", "defender", "atender", "ascender", "descender", "extender",
    "tender", "atravesar", "confesar", "gobernar", "negar", "regar", "fregar",
    "temblar", "tropezar", "acertar", "apretar", "alentar", "desalentar", "manifestar",
    "quebrar", "sembrar", "sosegar", "merendar", "helar", "nevar", "hervir",
    "adherir", "digerir", "interferir", "transferir", "conferir", "consentir", "presentir",
    "resentir", "pervertir", "desmentir", "discernir", "concernir",
}

_O_UE = {
    "poder", "volver", "devolver", "envolver", "resolver", "disolver", "mover",
    "conmover", "promover", "remover", "llover", "morder", "doler", "soler",
    "contar", "encontrar", "mostrar", "demostrar", "recordar", "acordar", "acostar",
    "almorzar", "costar", "probar", "comprobar", "aprobar", "sonar", "soñar",
    "volar", "rogar", "colgar", "soltar", "forzar", "reforzar", "esforzar",
    "renovar", "consolar", "tostar", "apostar", "avergonzar", "rodar", "tronar",
    "descontar", "encontrar", "recostar", "revolver", "torcer",
}

_E_I = {
    "pedir", "despedir", "impedir", "repetir", "servir", "vestir", "medir",
    "competir", "rendir", "gemir", "teñir", "reñir", "derretir", "concebir",
    "percibir", "expedir", "desvestir", "revestir",
}

_ZC_VERBS = {
    "conocer", "reconocer", "desconocer", "parecer", "aparecer", "desaparecer",
    "ofrecer", "crecer", "merecer", "obedecer", "desobedecer", "agradecer",
    "permanecer", "pertenecer", "establecer", "favorecer", "fortalecer", "florecer",
    "padecer", "carecer", "nacer", "renacer", "amanecer", "anochecer", "enriquecer",
    "empobrecer", "envejecer", "entristecer", "oscurecer", "esclarecer", "abastecer",
    "compadecer", "convencer", "ejercer",  # note convencer/ejercer are c>z, handled separately
}


def _replace_last(text: str, old: str, new: str) -> str:
    idx = text.rfind(old)
    if idx == -1:
        return text
    return text[:idx] + new + text[idx + len(old):]


def _conjugate_non_reflexive(inf: str):
    if inf in _EXACT_IRREGULARS:
        return _EXACT_IRREGULARS[inf]

    # -ducir verbs (conducir, producir, traducir, reducir, introducir, deducir, inducir)
    if inf.endswith("ducir"):
        stem = inf[:-5]
        return {
            "present": [
                stem + "duzco", stem + "duces", stem + "duce",
                stem + "ducimos", stem + "ducís", stem + "ducen",
            ],
            "preterite": [
                stem + "duje", stem + "dujiste", stem + "dujo",
                stem + "dujimos", stem + "dujisteis", stem + "dujeron",
            ],
            "imperfect": [stem + "duc" + e for e in _ER_IR_IMP],
            "future": [inf + e for e in _FUT],
        }

    # Compound verbs built on tener / poner / venir / hacer / decir / traer / ver
    for base_inf in ("tener", "poner", "venir", "hacer", "decir", "traer", "ver"):
        if inf.endswith(base_inf) and inf != base_inf:
            prefix = inf[: -len(base_inf)]
            if inf == "satisfacer":
                prefix = "satis"
                base_tbl = _EXACT_IRREGULARS["hacer"]
                return {
                    t: [
                        ("satisfago" if (t == "present" and i == 0) else
                         "satisfice" if (t == "preterite" and i == 0) else
                         prefix + ("f" + form[1:] if form.startswith("h") else form))
                        for i, form in enumerate(forms)
                    ]
                    for t, forms in base_tbl.items()
                }
            base_tbl = _EXACT_IRREGULARS[base_inf]
            res = {}
            for tense, forms in base_tbl.items():
                out = []
                for idx, form in enumerate(forms):
                    f = prefix + form
                    if base_inf == "tener" and tense == "present" and idx == 1:
                        f = prefix + "tienes"
                    out.append(f)
                res[tense] = out
            return res

    # -uir (construir, destruir, incluir, concluir, sustituir, influir, huir, contribuir, atribuir, distribuir)
    if inf.endswith("uir") and not inf.endswith(("guir", "quir")):
        stem = inf[:-3]
        return {
            "present": [
                stem + "uyo", stem + "uyes", stem + "uye",
                stem + "uimos", stem + "uís", stem + "uyen",
            ],
            "preterite": [
                stem + "uí", stem + "uiste", stem + "uyó",
                stem + "uimos", stem + "uisteis", stem + "uyeron",
            ],
            "imperfect": [stem + "u" + e for e in _ER_IR_IMP],
            "future": [inf + e for e in _FUT],
        }

    stem = inf[:-2]
    ending = inf[-2:]

    # Present tense
    if ending == "ar":
        pres_end = _AR_PRES
    elif ending == "er":
        pres_end = _ER_PRES
    else:
        pres_end = _IR_PRES

    pres = []
    for i, suf in enumerate(pres_end):
        s = stem
        if i in (0, 1, 2, 5):
            if inf in _E_IE:
                s = _replace_last(s, "e", "ie")
            elif inf in _O_UE:
                s = _replace_last(s, "o", "ue")
            elif inf in _E_I:
                s = _replace_last(s, "e", "i")
        if i == 0:
            if inf in _ZC_VERBS and inf not in ("convencer", "ejercer"):
                s = s[:-1] + "zc"
            elif inf.endswith(("cer", "cir")) and inf not in ("hacer", "decir") and inf not in _ZC_VERBS:
                if s.endswith("c"):
                    s = s[:-1] + "z"
            elif inf.endswith(("ger", "gir")):
                if s.endswith("g"):
                    s = s[:-1] + "j"
            elif inf.endswith("guir"):
                if s.endswith("gu"):
                    s = s[:-1]
            elif inf.endswith("aer") and inf != "traer" and inf != "caer":
                s = s + "ig"
        if inf.endswith(("iar", "uar")) and inf in {
            "enviar", "confiar", "guiar", "vaciar", "variar", "ampliar", "desviar",
            "criar", "esquiar", "fiar", "actuar", "continuar", "evaluar", "graduar", "situar",
        } and i in (0, 1, 2, 5):
            if s.endswith("i"):
                s = s[:-1] + "í"
            elif s.endswith("u"):
                s = s[:-1] + "ú"
        if inf == "avergonzar" and i in (0, 1, 2, 5):
            s = _replace_last(s, "ue", "üe")
        if inf == "forzar" and i in (0, 1, 2, 5):
            pass
        pres.append(s + suf)

    # Preterite tense
    if ending == "ar":
        pret_end = _AR_PRET
        pret = []
        for i, suf in enumerate(pret_end):
            s = stem
            if i == 0:
                if inf.endswith("car"):
                    s = s[:-1] + "qu"
                elif inf.endswith("gar"):
                    s = s + "u"
                elif inf.endswith("zar"):
                    s = s[:-1] + "c"
            pret.append(s + suf)
    else:
        pret_end = _ER_IR_PRET
        pret = []
        for i, suf in enumerate(pret_end):
            s = stem
            if ending == "ir" and i in (2, 5):
                if inf in _E_IE or inf in _E_I:
                    s = _replace_last(s, "e", "i")
                elif inf in _O_UE:
                    s = _replace_last(s, "o", "u")
            if inf.endswith("ñer") or inf.endswith("ñir") or inf.endswith("llir"):
                if i in (2, 5) and suf.startswith("i"):
                    suf = suf[1:]
            pret.append(s + suf)

    # Imperfect tense
    imp_end = _AR_IMP if ending == "ar" else _ER_IR_IMP
    imp = [stem + suf for suf in imp_end]

    # Future tense
    fut = [inf + suf for suf in _FUT]

    return {
        "present": pres,
        "preterite": pret,
        "imperfect": imp,
        "future": fut,
    }


def conjugate_verb(infinitive: str):
    inf = infinitive.strip().lower()
    is_refl = False
    base = inf
    if inf.endswith("se") and len(inf) > 4:
        is_refl = True
        base = inf[:-2]

    raw = _conjugate_non_reflexive(base)
    result = {}
    for tense, forms in raw.items():
        tense_map = {}
        for i, pron in enumerate(PRONOUNS):
            val = forms[i]
            if is_refl:
                val = f"{_REFL_PRONOUNS[i]} {val}"
            tense_map[pron] = val
        result[tense] = tense_map
    return result
