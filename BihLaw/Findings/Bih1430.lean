import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1430: driving exams in Hercegovačko-neretvanski kanton: 'zadaće i poslovi u vezi sa … vozačkim ispitima' of the Ministry of Internal Affairs (HNK Zakon o unutrašnjim poslovima čl. 2 tač. 6, čl. 3 st. 3) vs the exam carried out by the cantonal authority for education, before its commission (state Zakon o osnovama sigurnosti saobraćaja na putevima čl. 179 st. 1–2)

Rejected candidate, proved here (MH-1005).

HNK Zakon o unutrašnjim poslovima (ZUP; the Ministry's unofficial consolidation to 6/08, with 5/22 and 12/25 applied in this project):
* čl. 2: 'Unutrašnji poslovi iz nadležnosti Kantona su: 1. Provođenje svih zakona Kantona, Federacije … Bosne i Hercegovine …;
  … 6. Zadaće i poslovi u vezi sa: održavanjem javnih skupova, ličnim kartama, ličnim imenima, prijavama prebivališta i boravišta,
  jedinstvenim matičnim broj građana, matičnim knjigama, registracijom motornih vozila, vozačkim ispitima i izdavanjem vozačkih
  dozvola, i kretanjem i boravakom stranaca.'
* čl. 3 st. 3: 'Uprava za administraciju i podršku odgovorna je za poslove i zadaće navedene u članu 2. stav 1. tačka 6. …'

Zakon o osnovama sigurnosti saobraćaja na putevima u BiH (ZOBS):
* čl. 179 st. 1: 'Za poslove provođenja i organiziranja polaganja vozačkog ispita odgovorni su organi entiteta, kantona i Brčko
  Distrikta Bosne i Hercegovine, nadležni za obrazovanje.' St. 2: 'Polaganje vozačkog ispita vrši se pred komisijom koju imenuju
  organi iz stava (1) ovog člana …'.
* čl. 184 st. 1 tač. 3 and čl. 186 st. 1: a driving licence is issued to a person who has passed the exam.

The question the issue asks first: do 'zadaće i poslovi u vezi sa … vozačkim ispitima' mean holding the exam? Read here: no.
* One phrase, 'u vezi sa', governs the whole item, and for some of its subjects it cannot mean doing the thing named.
  'Matične knjige' are kept by the municipalities (FBiH Zakon o matičnim knjigama, 37/12 and 80/14, čl. 7 st. 1: 'Poslove vođenja matičnih knjiga
  organizuju i vrše jedinice lokalne samouprave'), while the cantonal Ministry has connected tasks: it keeps the second copy (čl. 58
  st. 1), inspects the municipal bodies (čl. 72 st. 4), decides which name is right (čl. 50a). Nor does 'u vezi sa … održavanjem javnih
  skupova' say that the Ministry holds the gatherings, or tač. 5 ('u vezi sa: nabavkom … oružja') that it is the one who buys the weapons.
* Where the item means the act itself it says so: 'izdavanjem vozačkih dozvola', beside the bare 'vozačkim ispitima'.
* What the Ministry's tasks are, the laws on each subject say (čl. 2 tač. 1; čl. 12 tač. 3: 'rješava u upravnim postupcima utvrđenim
  zakonom'). For the exam that leaves, for instance, checking that it was passed before a licence is issued.
`compatible` proves that both laws are then honoured; `literal_genuine` records the reading not followed.

Why BIH-1260 (Zapadnohercegovački kanton, MH-968) went the other way: that law names 'polaganje vozačkih ispita', the taking of the
exam, among 'poslovi koji se odnose na' things the Ministry does itself (identity cards, vehicle registration, licences); its item names no
registers and no holding of gatherings (its own indent says 'osiguranja javnih skupova'), and nothing in it shows the phrase used for merely connected tasks.

Modelling choices.
* Situation: one driving exam, by whether it is to be held in the canton and whether ZOBS is applied (čl. 256 st. 1). Conduct: which body
  carries it out, which appoints the commission, and which does the connected tasks.
* The education authority is another body than the Ministry of Internal Affairs (HNK Zakon o prosvjetnoj inspekciji čl. 1:
  'Ministarstva obrazovanja, nauke, kulture i sporta'); ZOBS čl. 9 tač. 37 leaves the choice of the competent body to the canton's law too.
* `enacted` of ZUP is left at its default: the issue 2/98 was not read, and across two legal orders the date decides nothing.
-/

namespace BihLaw.Findings.Bih1430

open BihLaw

/-- A body of the canton. -/
inductive Authority where
  /-- 'Ministarstvo unutrašnjih poslova', through its 'Uprava za administraciju i podršku' -/
  | interiorMinistry
  /-- 'organ kantona nadležan za obrazovanje' -/
  | education
  deriving DecidableEq, Repr

/-- A driving exam a candidate is to take. -/
structure Exam where
  /-- It is to be held in Hercegovačko-neretvanski kanton. -/
  inCanton : Bool
  /-- ZOBS is applied (six months after its entry into force, čl. 256 st. 1). -/
  stateLawApplied : Bool
  deriving DecidableEq, Repr

/-- How the exam is handled. -/
structure Handling where
  /-- Who carries out and organises the exam. -/
  carriedOutBy : Authority
  /-- Who appoints the commission before which it is taken. -/
  commissionBy : Authority
  /-- Who does the connected tasks (e.g. checks that the exam was passed before a licence is issued). -/
  connectedTasksBy : Authority
  deriving DecidableEq, Repr

/-- ZUP čl. 2 tač. 6 with čl. 3 st. 3 (quoted above).

Conditions encoded: an exam in the canton (the law is in force throughout). Compliant: the Ministry does the tasks connected with the exam. -/
def cantonal : Norm Exam Handling :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25",
        article := "čl. 2 tač. 6, čl. 3 st. 3" }
    scope := fun e => e.inCanton = true
    deontic := .duty fun _ h => h.connectedTasksBy = .interiorMinistry }

/-- ZOBS čl. 179 st. 1 and 2 (quoted above).

Conditions encoded: an exam in a canton (here this one) once the law is applied. Compliant: the authority for education carries the
exam out and appoints the commission. -/
def stateLaw : Norm Exam Handling :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26",
        article := "čl. 179 st. 1–2" }
    enacted := 20060208
    scope := fun e => e.inCanton = true ∧ e.stateLawApplied = true
    deontic := .duty fun _ h => h.carriedOutBy = .education ∧ h.commissionBy = .education }

/-- The authority for education holds the exam before its commission, the Ministry does the connected tasks: both laws are honoured, for
every exam. The rejection of BIH-1430, proved. -/
theorem compatible (e : Exam) : ¬ Collide cantonal stateLaw e :=
  fun ⟨_, _, h⟩ => h ⟨.education, .education, .interiorMinistry⟩ ⟨rfl, rfl, rfl⟩

theorem no_genuine : ¬ GenuineConflict cantonal stateLaw :=
  fun ⟨e, h, _⟩ => compatible e h

/-- ZUP on the candidate's reading: tasks 'u vezi sa … vozačkim ispitima' include carrying the exam out. -/
def cantonalHolding : Norm Exam Handling :=
  { cantonal with deontic := .duty fun _ h => h.carriedOutBy = .interiorMinistry }

/-- On that reading the laws would conflict for an exam held in the canton today, and no rule would settle it (two legal orders). The
rejection rests on the reading of 'u vezi sa'. -/
theorem literal_genuine : GenuineConflict cantonalHolding stateLaw :=
  ⟨⟨true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h, h', _⟩ => Authority.noConfusion (h.symm.trans h')⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1430
