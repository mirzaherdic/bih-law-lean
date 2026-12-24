import BihLaw.Defeasible

/-!
# BIH-1240, cross-check (MH-1259)

Second formalization, written from the claim and the text in `corpus/` only, before the first one was opened.

**Cantonal law** (Kanton 10, Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji):

* čl. 52 st. 2: "Ravnatelja predškolske ustanove imenuje i razrješava Upravno vijeće uz prethodnu suglasnost
  osnivača." St. 1: the director is chosen "na temelju javnog natječaja koji raspisuje Upravno vijeće". Čl. 50 tač. e: the
  board "imenuje ravnatelja predškolske ustanove".
* čl. 10 st. 3: institutions founded by other domestic and foreign persons and by religious communities are
  "privatne predškolske ustanove".
* čl. 38 st. 5: "Način izbora odgojitelja i stručnih suradnika u privatnoj predškolskoj ustanovi uređuje se aktom o
  osnivanju, Statutom i drugim općim aktima predškolske ustanove."
* čl. 47 st. 1, čl. 49 st. 1: the founder appoints the board, which is made up of the founder's, the parents' and the
  staff's members; so the board is not the founder.

**State law** (Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini):

* čl. 37 st. 4: "Direktora privatne predškolske ustanove imenuje osnivač."
* čl. 37 st. 1: the governing board appoints "po postupku koji se određuje zakonima ili propisima … kantona".
* čl. 53 st. 2: "Odredbe ovog zakona odnose se i na privatne predškolske ustanove."

**Readings.** (1) Čl. 52 governs private institutions too. The act counts them among its preschool institutions
(čl. 10 st. 3, čl. 11 st. 3, čl. 21, čl. 35), and where it wants another rule for them it writes one: čl. 38 st. 5 does
so for educators and expert associates, not for the director. Čl. 2 st. 3 ("Predškolske ustanove su javne ustanove")
cannot mean that private ones fall outside an act that provides for them. (2) State čl. 37 st. 4 names the appointing
body itself; what st. 1 leaves to the cantons is the procedure. (3) Prior consent to another body's appointment is not
an appointment. (4) Čl. 12 tač. d (the founding act has provisions "o imenovanju ravnatelja") does not say who appoints
and does not set čl. 52 aside.
-/

namespace BihLaw.Findings.Bih1240CrossCheck

inductive Body where
  | founder
  | governingBoard
  | other
  deriving DecidableEq

/-- The appointment of a director of a preschool institution in Kanton 10. -/
structure Situation where
  /-- founded by a person of cantonal čl. 10 st. 3; state čl. 18 st. 3 -/
  privateInstitution : Bool
  /-- the temporary director who prepares the start of work, before the institution is registered -/
  temporaryBeforeStart : Bool

structure Appointment where
  /-- the body that makes the appointment -/
  by_ : Body
  afterCompetition : Bool
  founderConsent : Bool

def canton (act gazette article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act, gazette, article }

/-- Čl. 52 st. 2 (with st. 1, čl. 50 tač. e): in every preschool institution the governing board appoints the director,
after a public competition and with the founder's prior consent. Exception: Zakon o ustanovama (Kanton 10) čl. 15 st. 1,
"Osnivač ustanove imenuje privremenog ravnatelja ustanove koji je ovlašten … obaviti pripreme za početak rada". -/
def cantonBoard : Norm Situation Appointment where
  source := canton "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji"
    "Narodne novine Hercegbosanske županije 8/09" "čl. 52 st. 2"
  enacted := 20091031
  scope := fun _ => True
  exceptions := [{ source := canton "Zakon o ustanovama" "Narodne novine Hercegbosanske županije 10/98" "čl. 15 st. 1"
                   holds := fun s => s.temporaryBeforeStart = true }]
  deontic := .duty fun _ c =>
    c.by_ = .governingBoard ∧ c.afterCompetition = true ∧ c.founderConsent = true

/-- Čl. 37 st. 4 (with čl. 53 st. 2): the founder appoints the director of a private preschool institution. -/
def stateFounder : Norm Situation Appointment where
  source := { jurisdiction := .state, rank := .law
              act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
              gazette := "Službeni glasnik BiH 88/07", article := "čl. 37 st. 4" }
  enacted := 20071121
  scope := fun s => s.privateInstitution = true
  deontic := .duty fun _ c => c.by_ = .founder

/-- Witness: a working private kindergarten in Kanton 10 needs a director. The cantonal act has its governing board
appoint, the state act its founder. The appointment is made by one body, and the board is not the founder. The norms are
of different legal orders and neither yields. -/
theorem conflict : GenuineConflict cantonBoard stateFounder := by
  refine ⟨⟨true, false⟩, ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [cantonBoard, List.mem_singleton] at he
    subst he
    simp
  · intro c ⟨h, hf⟩
    exact absurd (h.1.symm.trans hf) (by decide)

/-- Control: the state rule does not reach a public institution. -/
theorem no_collision_public (t : Bool) : ¬ Collide cantonBoard stateFounder ⟨false, t⟩ :=
  fun h => Bool.noConfusion (show false = true from h.2.1.1)

/-- Control: the temporary director of an institution being set up is the founder's to appoint under cantonal law too. -/
theorem no_collision_temporary (p : Bool) : ¬ Collide cantonBoard stateFounder ⟨p, true⟩ :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih1240CrossCheck
