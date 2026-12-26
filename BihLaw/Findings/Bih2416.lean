import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2416: other usual funeral costs of a USK police officer killed on duty: the amount set by the director of the Police Administration (KU čl. 37 st. 1 d) vs by the minister (ZPS čl. 93 st. 2 d)

Formalized in MH-1826.

Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije … i Sindikata policijskih službenika … (Službeni glasnik Unsko-sanskog
kantona 13/24; "KU"), čl. 37 st. 1: 'Policijski službenik koji u toku vršenja službene dužnosti izgubi život, sahranjuje se … na trošak Ministarstva, odnosno, Uprave, koji snose
sljedeće troškove: … d) druge uobičajene troškove u iznosu koji određuje direktor Uprave policije.'

Zakon o policijskim službenicima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst; "ZPS"):
* čl. 93 st. 1: 'Policijski službenik koji izgubi život na dužnosti sahranjuje se … na trošak Ministarstva.' St. 2: 'Ministarstvo snosi sljedeće posmrtne troškove: …
  d) druge uobičajene troškove u iznosu koji određuje ministar.'
* čl. 97 st. 1: agreements apply 'ukoliko nije drugačije određeno ovim Zakonom'. St. 2: the most favourable right, where 'neko pravo iz radnog odnosa' is regulated differently.

**No clause settles it.** St. 2 orders the sizes of a right. Here the right is the same in both texts and only the office that fixes the amount differs; neither office is the more favourable
one before it has decided, so st. 2 gives no answer to who decides. St. 1 names the norm to apply (the law's) and leaves the lower rule as one that collides, as decided in MH-1070
(`docs/method/conflicts.md`, "A collective agreement against a law"); read as an exception it removes the collision (`not_genuine_if_excluded`).

Modelling choices.
* Situation: an officer of the canton who lost life on duty while KU applies; the usual costs other than transport, travel and the grave have to be fixed; who bears them.
* Conduct: which office fixes the amount. There is one amount: a joint decision, or the minister's approval of the director's figure, is not the amount one of them 'određuje'.
* 'Ministarstva, odnosno, Uprave' is read as the Ministry and its Police Administration together ('koji snose'), and tač. d names the director for all such costs. If 'odnosno' split the cases, with the
  director fixing only what the Administration bears, the law, which speaks of the Ministry's costs, would not meet that rule (`no_collision_if_split`). Čl. 2 of the law makes the
  Administration a part of the Ministry, and KU names no office for the Ministry's share, which speaks for the reading taken.
-/

namespace BihLaw.Findings.Bih2416

open BihLaw

inductive Payer where
  | ministry
  | policeAdministration
  deriving DecidableEq, Repr

/-- The death of a police officer of Unsko-sanski kanton while the agreement applies, with other usual funeral costs to be fixed. -/
structure Death where
  /-- the officer lost life while on duty -/
  onDuty : Bool
  /-- whose budget bears the costs -/
  borneBy : Payer
  deriving DecidableEq, Repr

inductive Office where
  | director
  | minister
  deriving DecidableEq, Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24", article }

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article }

/-- KU čl. 37 st. 1 tač. d (quoted above). Condition: the officer lost life on duty. Compliant: the director fixes the amount. -/
def agreementDirector : Norm Death Office :=
  { source := kuSource "čl. 37 st. 1 tač. d"
    enacted := 20240402
    scope := fun d => d.onDuty = true
    deontic := .duty fun _ o => o = .director }

/-- ZPS čl. 93 st. 2 tač. d (quoted above). Conditions: the officer lost life on duty; the costs are the Ministry's. Compliant: the minister fixes the amount. -/
def lawMinister : Norm Death Office :=
  { source := zpsSource "čl. 93 st. 2 tač. d"
    scope := fun d => d.onDuty = true ∧ d.borneBy = .ministry
    deontic := .duty fun _ o => o = .minister }

/-- An officer killed on duty, the costs borne by the Ministry. -/
def witness : Death := { onDuty := true, borneBy := .ministry }

/-- An officer of the canton is killed on duty and the Ministry bears the funeral: the agreement has the director fix the other usual costs, the law the minister. One office fixes one amount, so not both
rules are kept. The agreement stands below the law, and no reconciling rule decides. -/
theorem conflict : GenuineConflict agreementDirector lawMinister :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h₁, h₂⟩ => Office.noConfusion (h₁.symm.trans h₂)⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The rule to apply is the law's: it is the higher one. -/
theorem law_prevails : Prevails lawMinister agreementDirector witness :=
  (superior_beats_posterior (a := lawMinister) (b := agreementDirector) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) (Norm.applies_of_no_exceptions rfl rfl)).2

/-- Control, 'odnosno' read as splitting the cases: the director fixes only what the Police Administration bears. -/
def agreementDirectorSplit : Norm Death Office :=
  { agreementDirector with scope := fun d => d.onDuty = true ∧ d.borneBy = .policeAdministration }

theorem no_collision_if_split (d : Death) : ¬ Collide agreementDirectorSplit lawMinister d :=
  fun hc => Payer.noConfusion (hc.1.1.2.symm.trans hc.2.1.1.2)

/-- Control: for a death outside duty neither rule applies (KU čl. 37 st. 3 and ZPS čl. 94 st. 2 do). -/
theorem no_collision_off_duty (d : Death) (h : d.onDuty = false) : ¬ Collide agreementDirector lawMinister d :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1)

/-- Control, the other reading of čl. 97 st. 1: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm Death Office :=
  { agreementDirector with exceptions := [{ source := zpsSource "čl. 97 st. 1", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded lawMinister :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih2416
