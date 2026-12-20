"""Priority of a new Linear queue issue, from its title (docs/roadmap.md "Keeping the queue alive"; MH-727).

Owner decision (MH-727): breadth and scope discovery run before certification. So

- breadth work is filed at P2 (High): ingesting acts, acquiring their sources (fetching, recovering, finding and
  applying an amendment or correction, a missing framework act) and extracting their norms, also a follow-up split
  of such work ("part 2", "the rest of …"); and a canton's candidate search ("<canton>: find candidates in …");
- certification work (certify, prove, cross-check) keeps the filing path's default, as does everything else.

The defaults are the paths' own: follow-ups (`scripts/queue.py add`) are P3, the planned backlog
(`scripts/plan_backlog.py`) is P4. A title that names certification work in any clause stays certification work,
even when it also ingests ("ingest X and certify BIH-…"). Linear priorities: 1 urgent, 2 high, 3 medium, 4 low,
0 none. A priority already set is never lowered (`raised`).
"""
import re

BREADTH_PRIORITY = 2
FOLLOW_UP_DEFAULT = 3
PLANNED_DEFAULT = 4

# The ten cantons of the Federation (as in scripts/plan_backlog.py) and their usual short names.
CANTON_WORDS = re.compile(r"\b(kanton\w*|canton\w*|županij\w*|USK|TK|ZDK|BPK|SBK|HNK|ZHK|KS|K10)\b", re.I)

# The task starts the title or follows a "Subject: " prefix; a later clause follows ";", "," or "and".
_HEAD = r"(?:^|:\s*)"
_CLAUSE = r"(?:^|[:;,]\s*|\band\s+|\bthen\s+)"

CERTIFICATION = re.compile(_CLAUSE + r"(certify|cross-check|cross check|prove|formali[sz]e)\b", re.I)
BREADTH = re.compile(_HEAD + r"(re-?ingest|ingest|extract|fetch|acquire|download|recover|sources?\b"
                     r"|find\b[^:;]*?\band apply|find the (ispravka|gazette|official|original)\b)", re.I)
MISSING_FRAMEWORK = re.compile(r"\bmissing\b[^;:]*\bframework (acts?|laws?|zakon\w*)\b", re.I)
# Work on the tools, the method or the plan is not breadth work, whatever its verb ("Tooling: extract tables …").
NOT_CORPUS = re.compile(r"^(tooling|linter|lint|telemetry|method|paper|bootstrap|plan|maintenance|discovery"
                        r"|lexifina[^:]*|lean core|loopholes)\s*:", re.I)
# "<canton>: find candidates in …", or "Find candidates: <canton> …" (the canton opens what follows the colon;
# a federal act that only mentions a canton further on is not a canton's search).
CANTON_SUBJECT = re.compile(r"^(?P<subject>[^:]*):\s*find candidates\b", re.I)
CANTON_OBJECT = re.compile(r"^find candidates\b[^:]*:\s*(?P<object>(\S+\s*){1,3})", re.I)


def classify(title: str) -> str:
    """'certification', 'breadth' or 'other'."""
    t = " ".join(title.split())
    if CERTIFICATION.search(t):
        return "certification"
    if NOT_CORPUS.match(t):
        return "other"
    if BREADTH.search(t) or MISSING_FRAMEWORK.search(t):
        return "breadth"
    subject, obj = CANTON_SUBJECT.match(t), CANTON_OBJECT.match(t)
    if (subject and CANTON_WORDS.search(subject["subject"])) or (obj and CANTON_WORDS.search(obj["object"])):
        return "breadth"
    return "other"


def priority(title: str, default: int) -> int:
    """The Linear priority to file `title` at: P2 for breadth work, else the filing path's `default`."""
    return BREADTH_PRIORITY if classify(title) == "breadth" else default


def raised(current: int, target: int) -> int | None:
    """The priority to set on an existing issue so it is at least `target`, or None to leave it.

    Only raises: an issue already at `target` or higher (a smaller number other than 0) keeps its priority."""
    if current and current <= target:
        return None
    return target
