import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1806: driving exams in Srednjobosanski kanton: 'poslovi i zadaci u vezi sa … vozačkim ispitima' of the Ministry of Internal Affairs (SBK Zakon o unutarnjim poslovima čl. 2 tač. 6, čl. 3 st. 3) vs the exam carried out by the cantonal authority for education, before its commission (state Zakon o osnovama sigurnosti saobraćaja na putevima čl. 179 st. 1–2)

Rejected candidate, proved here (MH-1319). Same wording and same result as BIH-1430 (Hercegovačko-neretvanski kanton).

SBK Zakon o unutarnjim poslovima (ZUP; 3/97, Croatian edition, with its amendments to 4/05 applied in this project):
* čl. 2: 'Unutarnji poslovi iz nadležnosti Kantona su: 1. Provedba zakona Kantona, Federacije … i Bosne i Hercegovine …; … 6. Poslovi i
  zadaci u vezi sa: osobnim iskaznicama, osobnim imenima, prijavljivanjem prebivališta i boravka, jedinstvenim matičnim brojem građana,
  matičnim knjigama, izdavanjem putnih isprava, registracijom motornih vozila, vozačkim ispitima i izdavanjem vozačkih dozvola,
  nadgledanjem provođenja pravila o zaštiti od požara i eksplozija te kretanjem i boravkom stranaca.'
* čl. 3 st. 3: 'Uprava za administraciju i potporu odgovorna je za poslove i zadatke navedene u točki 6. …'

Zakon o osnovama sigurnosti saobraćaja na putevima u BiH (ZOBS):
* čl. 179 st. 1: 'Za poslove provođenja i organiziranja polaganja vozačkog ispita odgovorni su organi entiteta, kantona i Brčko
  Distrikta Bosne i Hercegovine, nadležni za obrazovanje.' St. 2: 'Polaganje vozačkog ispita vrši se pred komisijom koju imenuju
  organi iz stava (1) ovog člana …'.

SBK Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave (15/12, 11/19):
* čl. 12: 'Ministarstvo obrazovanja, nauke, mladih, kulture i sporta obavlja … poslove … i to: … provođenje i organizovanje polaganja
  vozačkog ispita; kontrolu nad provođenjem propisa o osposobljavanju kandidata za vozača motornih vozila; …'
* čl. 5, the Ministry of Internal Affairs: '… registrovanje motornih vozila; vozačke dozvole; …', no driving exams.

Do 'poslovi i zadaci u vezi sa … vozačkim ispitima' mean holding the exam? Read here: no.
* One phrase, 'u vezi sa', governs the whole item, and for 'matičnim knjigama' it cannot mean doing the thing named: the municipalities
  keep the registers (FBiH Zakon o matičnim knjigama čl. 7 st. 1), the cantonal Ministry has connected tasks (čl. 50a, 58 st. 1, 72 st. 4).
* Where the item means the act itself it says so: 'izdavanjem putnih isprava', 'izdavanjem vozačkih dozvola'.
* The canton itself reads its competences so: its later law on the ministries, in the very words of ZOBS čl. 179 st. 1, gives the holding of
  the exam to the Ministry of Education and leaves the Ministry of Internal Affairs the licences.
`compatible` proves that the two laws are then honoured, `jointly` that all three are; `literal_genuine` records the reading not followed.

BIH-1260 (Zapadnohercegovački kanton) went the other way on other words: 'polaganje vozačkih ispita', the taking of the exam itself.

Modelling choices: as in BIH-1430. Situation: one driving exam; conduct: who carries it out, who appoints the commission, who does the
connected tasks. A correction of 15/12 (17/12) is not in the corpus; the rejection does not rest on that law, which only confirms it.
-/

namespace BihLaw.Findings.Bih1806

open BihLaw

/-- A body of the canton. -/
inductive Authority where
  /-- 'Ministarstvo unutarnjih poslova', through its 'Uprava za administraciju i potporu' -/
  | interiorMinistry
  /-- The authority 'nadležan za obrazovanje': 'Ministarstvo obrazovanja, nauke, mladih, kulture i sporta' -/
  | education
  deriving DecidableEq, Repr

/-- A driving exam a candidate is to take. -/
structure Exam where
  /-- It is to be held in Srednjobosanski kanton. -/
  inCanton : Bool
  /-- ZOBS is applied (six months after its entry into force, čl. 256 st. 1). -/
  stateLawApplied : Bool
  /-- The canton's law on the ministries (15/12) is in force. -/
  ministriesLawInForce : Bool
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

Conditions encoded: an exam in the canton (the law is in force throughout). Compliant: the Ministry does the tasks connected with the exam.
The wording is that of 17/02 (čl. 1 and 2), in force on 6 December 2002, adopted by the Assembly in 2/03. -/
def cantonal : Norm Exam Handling :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05",
        article := "čl. 2 tač. 6, čl. 3 st. 3" }
    enacted := 20021206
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

/-- The canton's law on the ministries čl. 12 (quoted above).

Conditions encoded: an exam in the canton while that law is in force. Compliant: the Ministry of Education carries the exam out. (Its exact
date of entry into force is not known, so `enacted` is left at its default; nothing here uses it.) -/
def ministriesLaw : Norm Exam Handling :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave Srednjobosanskog kantona",
        gazette := "Službene novine Srednjobosanskog kantona 15/12, 11/19",
        article := "čl. 12" }
    scope := fun e => e.inCanton = true ∧ e.ministriesLawInForce = true
    deontic := .duty fun _ h => h.carriedOutBy = .education }

/-- The authority for education holds the exam before its commission, the Ministry of Internal Affairs does the connected tasks: both laws
are honoured, for every exam. The rejection of BIH-1806, proved. -/
theorem compatible (e : Exam) : ¬ Collide cantonal stateLaw e :=
  fun ⟨_, _, h⟩ => h ⟨.education, .education, .interiorMinistry⟩ ⟨rfl, rfl, rfl⟩

theorem no_genuine : ¬ GenuineConflict cantonal stateLaw :=
  fun ⟨e, h, _⟩ => compatible e h

/-- `h` does what the duty `n` demands of the exam `e`. -/
def Honours (n : Norm Exam Handling) (e : Exam) (h : Handling) : Prop :=
  match n.deontic with
  | .duty compliant => compliant e h
  | .permission _ => True

/-- The same handling honours all three laws at once. -/
theorem jointly (e : Exam) : ∃ h : Handling,
    Honours cantonal e h ∧ Honours stateLaw e h ∧ Honours ministriesLaw e h :=
  ⟨⟨.education, .education, .interiorMinistry⟩, rfl, ⟨rfl, rfl⟩, rfl⟩

/-- ZUP on the candidate's reading: tasks 'u vezi sa … vozačkim ispitima' include carrying the exam out. -/
def cantonalHolding : Norm Exam Handling :=
  { cantonal with deontic := .duty fun _ h => h.carriedOutBy = .interiorMinistry }

/-- On that reading the laws would conflict for an exam held in the canton today, and no rule would settle it (two legal orders). The
rejection rests on the reading of 'u vezi sa'. -/
theorem literal_genuine : GenuineConflict cantonalHolding stateLaw :=
  ⟨⟨true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h, h', _⟩ => Authority.noConfusion (h.symm.trans h')⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1806
