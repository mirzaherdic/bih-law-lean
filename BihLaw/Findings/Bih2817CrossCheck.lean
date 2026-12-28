import BihLaw.Defeasible

/-!
# BIH-2817, second formalization (MH-2771)

Written from the claim and the texts in `corpus/`, without reading `BihLaw.Findings.Bih2817` or the finding's explanation
(`docs/method/cross-check.md`).

The FBiH law on demobilised veterans gives the 'novčana egzistencijalna naknada' to the 'supruga umrlog demobiliziranog
branioca' (čl. 19 st. 4 and 5). No provision gives it to the husband of a woman veteran who died. The state law forbids
different treatment because of sex in social protection.

The situation holds the facts a widow and a widower share; the conduct is what the municipal service (čl. 23) decides on the
claim of each. So refusing both is among the conducts too: it breaches čl. 19, which gives the allowance to the widow.

**'Supruga' is read as the wife only.** The law says 'bračni partner' where it means either spouse (čl. 3), and it has no article
under which a word in one gender covers both. The other reading is the control `no_conflict_if_spouse_of_either_sex`.
-/

namespace BihLaw.Findings.Bih2817CrossCheck

open BihLaw

/-- The surviving spouse: the wife of a man or the husband of a woman who was a demobilised veteran. -/
inductive Survivor where
  | widow
  | widower
  deriving Repr, DecidableEq

/-- Two surviving spouses, a widow and a widower, who claim the allowance from the same service and whose facts are the same. -/
structure Situation where
  /-- The other spouse was a 'demobilizirani branilac' of čl. 2 and has died: at least a year in the Oružane snage between
  18. 9. 1991 and 22. 4. 1996, and none of the circumstances of čl. 36 of the law 33/04. -/
  spouseOfDeadVeteran : Bool
  /-- 'ako je umrli bio pripadnik Oružanih snaga najmanje 12 mjeseci' -/
  monthsServed : Nat
  /-- 'povratnika u entitet Republika Srpska ili Brčko Distrikt BiH' (st. 4) -/
  returnee : Bool
  /-- completed years on the day of the claim -/
  age : Nat
  /-- Monthly income above 50 % of the minimum pension: of December of the year before (81/23), from 1. 1. 2027 of December 2024
  with all increases (59/26). -/
  incomeOverLimit : Bool
  /-- The survivor is a demobilised veteran too and meets st. 1, 2 or 3 in person. -/
  ownVeteranGround : Bool
  /-- day of the decision, `YYYYMMDD` -/
  decidedOn : Nat
  deriving Repr, DecidableEq

/-- What the service decides on the claim of each: `true` grants the allowance. -/
structure Conduct where
  grants : Survivor → Bool

def veteransSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26"
    article := "čl. 19 st. 4 and 5; čl. 18; čl. 23 st. 1; čl. 52 st. 1 tač. b" }

def banSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 1 and 2; čl. 6 tač. c" }

/-- The facts st. 4 or st. 5 asks for, the spouse's sex apart. St. 4: a returnee's spouse 'bez obzira na godine života'. St. 5:
'na dan podnošenja zahtjeva ima navršenih 57 godina života'. Both: 'ne ostvaruje mjesečne prihode u iznosu većem od 50%
minimalne penzije' and twelve months of service. -/
def SpouseFacts (s : Situation) : Prop :=
  12 ≤ s.monthsServed ∧ s.incomeOverLimit = false ∧ (s.returnee = true ∨ 57 ≤ s.age)

/-- Who has the right under čl. 19: a survivor who is a veteran with an own ground (st. 1 to 3), or the 'supruga' of st. 4 and 5.
St. 7 (one ground only, by choice) changes nothing in whether there is a right. St. 6 leaves wives under 57 to cantonal rules, not
to this allowance. -/
def Entitled (s : Situation) (x : Survivor) : Prop :=
  s.ownVeteranGround = true ∨ (x = .widow ∧ SpouseFacts s)

/-- Čl. 19 with čl. 23 st. 1: the municipal service decides at first instance, and it grants the claim exactly where the
conditions hold.

* It must grant where they do: 'pripada od prvog dana narednog mjeseca' (čl. 24); denying a right is a misdemeanour (čl. 52
  st. 1 tač. a).
* It must refuse where they do not: the allowance 'se dodjeljuje pod uslovima … propisanim ovim zakonom' (čl. 18), and čl. 52 st. 1
  tač. b punishes whoever 'omogući korištenje prava licu kojem ne pripada pravo prema ovom zakonu'. No provision lets the service
  give it as a favour.

St. 4 and 5 were added by 29/22 (14. 4. 2022); the date is the eighth day after. No clause gives way to another law. -/
def veterans : Norm Situation Conduct :=
  { source := veteransSource
    enacted := 20220422
    scope := fun s => s.spouseOfDeadVeteran = true ∧ 20220422 ≤ s.decidedOn
    deontic := .duty fun s c => ∀ x, c.grants x = true ↔ Entitled s x }

/-- Čl. 5, first sentence: 'Zakonske mjere i radnje neće se smatrati diskriminacijskim kada se svode na nepovoljno razlikovanje ili
različito postupanje ako su zasnovane na objektivnoj i razumnoj opravdanosti.' -/
def justified : OpenTerm Situation :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := { banSource with article := "čl. 5" }
    decidedBy := "the court in the lawsuit of čl. 12"
    why := "the law gives no measure of what is objective and reasonable" }

/-- Čl. 5, second sentence, for the measures of its list: 'kada se njima ostvaruje legitiman cilj i ako postoji razuman odnos
proporcionalnosti između sredstava koja se koriste i cilja koji se nastoji realizirati'. Of the list only tač. a ('privremenih
posebnih mjera', among others for 'žene') comes near; čl. 19 names no aim and no end date, but whether it is such a measure is
left inside the term. Tač. d is on the age for retirement and tač. g on rights and duties 'iz porodičnog odnosa'; the allowance is
neither. -/
def specialMeasure : OpenTerm Situation :=
  { term := "razuman odnos proporcionalnosti između sredstava koja se koriste i cilja koji se nastoji realizirati"
    source := { banSource with article := "čl. 5 tač. a" }
    decidedBy := "the court in the lawsuit of čl. 12"
    why := "a weighing of means and aim for the measures of the list" }

def article5 : Exception Situation :=
  { source := { banSource with article := "čl. 5" }, holds := fun s => justified.Holds s ∨ specialMeasure.Holds s }

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … na osnovu …
spola'; čl. 3 st. 1: a worse position than another person's 'u sličnim situacijama', here on the same facts. Čl. 2 st. 2: the ban
binds 'sve javne organe … u svim oblastima', social protection by name. Čl. 6: 'postupanje svih javnih tijela na nivou … entiteta,
kantona … općinskih institucija i tijela', tač. c 'socijalne naknade, socijalnu pomoć'. So it binds the service in every situation
of the type. Čl. 24 st. 1 puts this law first 'u postupcima po ovom zakonu', which the claim for the allowance is not; left out. -/
def ban : Norm Situation Conduct :=
  { source := banSource
    enacted := 20090805
    scope := fun s => 20090805 ≤ s.decidedOn
    exceptions := [article5]
    deontic := .duty fun _ c => c.grants .widower = c.grants .widow }

theorem unsettled : ¬ Settled veterans ban ∧ ¬ Settled ban veterans :=
  unsettled_of_order_ne (show Jurisdiction.fbih ≠ .state by decide) id id

/-- The collision wherever a widow has the allowance as a widow, if a court finds neither ground of čl. 5. -/
theorem conflict_each {s : Situation} (hv : s.spouseOfDeadVeteran = true) (hd : 20220422 ≤ s.decidedOn)
    (ho : s.ownVeteranGround = false) (hf : SpouseFacts s)
    (hj : ¬ justified.Holds s) (hm : ¬ specialMeasure.Holds s) : GenuineConflictAt veterans ban s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hv, hd⟩, ⟨Nat.le_trans (by decide) hd, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    cases he with
    | head => exact fun h => h.elim hj hm
    | tail _ h' => cases h'
  · intro c hc
    have hw : c.grants .widow = true := (hc.1 .widow).2 (Or.inr ⟨rfl, hf⟩)
    have he : c.grants .widower = c.grants .widow := hc.2
    rcases (hc.1 .widower).1 (he.trans hw) with h | h
    · rw [ho] at h; cases h
    · cases h.1

/-- Both are 60, without income and no veterans themselves; the dead spouses served 24 months and were no returnees. The claims are
decided in September 2026. -/
def witness : Situation :=
  { spouseOfDeadVeteran := true, monthsServed := 24, returnee := false, age := 60, incomeOverLimit := false
    ownVeteranGround := false, decidedOn := 20260915 }

/-- **BIH-2817**, if a court finds that čl. 5 does not justify the difference. A widow and a widower of demobilised veterans, both
60 and without income, claim the allowance. Čl. 19 st. 5 gives it to her, and nothing gives it to him; the state law wants one
answer for both. -/
theorem conflict (hj : ¬ justified.Holds witness) (hm : ¬ specialMeasure.Holds witness) : GenuineConflict veterans ban :=
  ⟨witness, conflict_each rfl (by decide) rfl ⟨by decide, rfl, Or.inr (by decide)⟩ hj hm⟩

/-- The same for the spouses of returnees (st. 4), here at 40. -/
def witnessReturnee : Situation := { witness with returnee := true, age := 40 }

theorem conflict_returnee (hj : ¬ justified.Holds witnessReturnee) (hm : ¬ specialMeasure.Holds witnessReturnee) :
    GenuineConflict veterans ban :=
  ⟨witnessReturnee, conflict_each rfl (by decide) rfl ⟨by decide, rfl, Or.inl rfl⟩ hj hm⟩

/-! ## Controls -/

/-- If a court finds either ground of čl. 5, nothing collides in that situation. -/
theorem no_collision_if_justified (s : Situation) (h : justified.Holds s ∨ specialMeasure.Holds s) :
    ¬ GenuineConflictAt veterans ban s :=
  not_genuine_of_defeated (Or.inr ⟨article5, List.mem_singleton.mpr rfl, h⟩)

/-- The reading not taken: 'supruga' stands for the spouse of either sex. -/
def veteransEitherSex : Norm Situation Conduct :=
  { veterans with deontic := .duty fun s c => ∀ x, c.grants x = true ↔ (s.ownVeteranGround = true ∨ SpouseFacts s) }

/-- Then both claims have one answer and nothing collides. -/
theorem no_conflict_if_spouse_of_either_sex : ¬ GenuineConflict veteransEitherSex ban := by
  intro ⟨s, hc, _⟩
  by_cases h : s.ownVeteranGround = true ∨ SpouseFacts s
  · exact hc.2.2 ⟨fun _ => true⟩ ⟨fun _ => ⟨fun _ => h, fun _ => rfl⟩, rfl⟩
  · exact hc.2.2 ⟨fun _ => false⟩ ⟨fun _ => ⟨fun h' => (by cases h'), fun h' => absurd h' h⟩, rfl⟩

/-- The reading not taken: čl. 19 only gives a right and orders no refusal. -/
def veteransRightOnly : Norm Situation Conduct :=
  { veterans with deontic := .duty fun s c => ∀ x, Entitled s x → c.grants x = true }

/-- Then a service that grants both honours both laws. -/
theorem no_conflict_if_right_only : ¬ GenuineConflict veteransRightOnly ban :=
  fun ⟨_, hc, _⟩ => hc.2.2 ⟨fun _ => true⟩ ⟨fun _ _ => rfl, rfl⟩

/-- Where the widow has no right as a widow (under 57 and no returnee's wife, too much income), nothing collides. -/
theorem no_collision_outside (s : Situation) (h : ¬ SpouseFacts s) : ¬ GenuineConflictAt veterans ban s := by
  intro hg
  by_cases ho : s.ownVeteranGround = true
  · exact hg.1.2.2 ⟨fun _ => true⟩ ⟨fun _ => ⟨fun _ => Or.inl ho, fun _ => rfl⟩, rfl⟩
  · exact hg.1.2.2 ⟨fun _ => false⟩
      ⟨fun _ => ⟨fun h' => (by cases h'), fun h' => h'.elim (fun a => absurd a ho) (fun a => absurd a.2 h)⟩, rfl⟩

end BihLaw.Findings.Bih2817CrossCheck
