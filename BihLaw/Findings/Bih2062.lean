import BihLaw.Defeasible

/-!
# BIH-2062 (rejected): time for the decision on a reported change on the land that needs an inspection and survey on the spot (FBiH Zakon o premjeru i katastru zemljišta čl. 59 st. 1, čl. 60; FBiH Zakon o upravnom postupku čl. 216 st. 2)

* Zakon o premjeru i katastru zemljišta (PKZ; 14/78 to 61/22) čl. 59 st. 1: 'Prijave o promjenama na zemljištu primljene do 31. avgusta za čije
  rješenje je potrebno izvršiti uviđaj i premjer na licu mjesta, nadležni opštinski organ uprave dužan je da riješi do 31. oktobra tekuće godine.'
* PKZ čl. 60, third paragraph: the body 'dužan je da najdalje do konca marta svake godine donese rješenje o svim provedenim promjenama … u prethodnoj
  godini i dostavi ga korisniku zemljišta'.
* Zakon o upravnom postupku (ZUP; 2/98, 48/99, 61/22) čl. 216 st. 2: 'U ostalim slučajevima … nadležni organ je dužan donijeti rješenje i dostaviti ga
  stranci najkasnije u roku od 60 dana, ako posebnim propisom nije određen kraći rok.'
* ZUP čl. 3: 'U upravnim oblastima za koje je federalnim zakonom propisan poseban postupak, postupa se po odredbama tog zakona, s tim da se po
  odredbama ovog zakona postupa u svim pitanjima koja nisu uređena posebnim zakonom.'

Formalized in MH-1488. The PKZ is read as a permission to decide up to its limit, as in BIH-2043, its twin in the law on the real property cadastre;
two ceilings never clash as duties.

**ZUP čl. 3 leaves the question to the PKZ** (`not_genuine`, whatever the dates of the provisions and whichever limit of the PKZ counts).
* *A federal law.* The PKZ is a law of the former Republic kept in force by the FBiH Constitution čl. IX.5 st. 1. The Federation's Parliament amended it
  in 61/22, after the ZUP, and added a paragraph to čl. 60 itself. The land registers law (19/03) čl. 93, which confirms the twin law, does not name the PKZ.
* *A special procedure.* PKZ čl. 1: the survey, the cadastre and their maintenance are done 'po postupku utvrđenom ovim zakonom'; čl. 54–62 regulate
  the report, the inspection, the entry and the decision with their time limits.
* *A question it regulates.* The time for deciding a report received by 31 August is regulated by čl. 59 st. 1 and čl. 60 themselves.
* ZUP čl. 2 and 304 st. 1 and the clause 'ako posebnim propisom nije određen kraći rok' do not stand against this, for the reasons given in
  `BihLaw/Findings/Bih2043.lean`.

**The other reading.** If the words 'kraći rok' shut out longer periods of special federal laws too, čl. 3 would not reach this question, and an
earlier special law would stand against a later general one: the pair would be open (`conflict_if_closed`).
-/

namespace BihLaw.Findings.Bih2062

open BihLaw

/-- A matter before a municipal body on a party's request, or of its own motion in the party's interest. -/
inductive Matter where
  /-- a report of a change on the land (PKZ čl. 57 st. 1) received by 31 August that needs an inspection and survey on the spot, where no real property
  cadastre is established; the days from the report to 31 October of the year and to 31 March of the next -/
  | landReport (toOctober toMarch : Nat)
  /-- any other matter; `examination`: a special examination procedure or another reason of čl. 216 st. 1 rules out a decision without delay -/
  | other (examination : Bool)
  deriving DecidableEq, Repr

/-- The days, counted from the report or request, on which the decision is made and served. -/
structure Timing where
  decided : Nat
  served : Nat
  order : decided ≤ served

/-- Which limit of the PKZ the decision on the report has: 'da riješi do 31. oktobra' (čl. 59 st. 1), or, if that means only the work on the spot, the
'rješenje' by the end of March (čl. 60). The result is the same. -/
inductive Limit where
  | october
  | march

def limit : Limit → Matter → Nat
  | .october, .landReport o _ => o
  | .march, .landReport _ m => m
  | _, .other _ => 0

/-- PKZ čl. 59 st. 1 with čl. 60 (quoted above). `date`: entry into force, in 1978; the day is not known (`meta.json`). -/
def cadastreTime (l : Limit) (date : Nat) : Norm Matter Timing :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o premjeru i katastru zemljišta",
        gazette := "Službeni list SRBiH 14/78, 12/87, 26/90; Službeni list RBiH 4/93, 13/94 (not applied); Službene novine Federacije BiH 61/22",
        article := "čl. 59 st. 1, čl. 60" }
    enacted := date
    scope := fun m => ∃ o n, m = .landReport o n
    deontic := .permission fun m t => t.decided ≤ limit l m }

/-- The decision cannot be made without delay: ZUP čl. 216 st. 2 ('u ostalim slučajevima'). An inspection and survey on the spot is such a case. -/
def NeedsExamination : Matter → Prop
  | .landReport _ _ => True
  | .other e => e = true

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZUP čl. 3 (quoted above): a question a special procedure of a federal law regulates, here the time for the decision on such a report. -/
def specialProcedure : Exception Matter :=
  { source := zup "čl. 3", holds := fun m => ∃ o n, m = .landReport o n }

/-- ZUP čl. 216 st. 2 (quoted above): decided and served within 60 days. `es`: what čl. 3 takes out. -/
def sixtyDays (date : Nat) (es : List (Exception Matter)) : Norm Matter Timing :=
  { source := zup "čl. 216 st. 2"
    enacted := date
    scope := NeedsExamination
    exceptions := es
    deontic := .duty fun _ t => t.decided ≤ 60 ∧ t.served ≤ 60 }

/-- **BIH-2062 is no genuine conflict**: čl. 3 leaves the time of these decisions to the PKZ, whichever provision is the younger. -/
theorem not_genuine (l : Limit) (d₁ d₂ : Nat) : ¬ GenuineConflict (cadastreTime l d₁) (sixtyDays d₂ [specialProcedure]) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨specialProcedure, List.mem_singleton.2 rfl, h.1.1.1⟩) h

/-- The ZUP keeps every other matter that needs an examination. -/
theorem others_keep_sixty_days (date : Nat) : (sixtyDays date [specialProcedure]).applies (.other true) :=
  ⟨rfl, fun e he => by
    cases List.mem_singleton.1 he
    exact fun ⟨_, _, h⟩ => Matter.noConfusion h⟩

theorem more_specific (l : Limit) (d₁ d₂ : Nat) : MoreSpecific (cadastreTime l d₁) (sixtyDays d₂ []) := by
  refine ⟨?_, .other true, rfl, fun ⟨_, _, h⟩ => Matter.noConfusion h⟩
  intro m ⟨a, d, h⟩
  subst h
  exact trivial

/-- Received on 1 March (244 days to 31 October, 395 to 31 March), decided and served on 15 October, the 228th day: in time under the PKZ, late under
ZUP čl. 216 st. 2. -/
theorem collide_without_art3 (l : Limit) (d₁ d₂ : Nat) : Collide (cadastreTime l d₁) (sixtyDays d₂ []) (.landReport 244 395) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨_, _, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨228, 228, Nat.le_refl _⟩,
    (by cases l <;> decide : (228 : Nat) ≤ limit l (.landReport 244 395)), fun h => absurd h.1 (by decide)⟩

/-- What the rejection rests on: did čl. 3 not reach time limits longer than those of čl. 216, the earlier special law (any day of 1978) would stand
against the later general one (ZUP in force 28. 1. 1998). -/
theorem conflict_if_closed (l : Limit) (d : Nat) (h₁ : 19780101 ≤ d) (h₂ : d ≤ 19781231) :
    GenuineConflict (cadastreTime l d) (sixtyDays 19980128 []) :=
  ⟨_, collide_without_art3 l _ _,
    unsettled_specialis_posterior ⟨rfl, rfl, more_specific l _ _⟩
      ⟨rfl, rfl, by simp [cadastreTime, sixtyDays, zup], show 0 < d by omega, show d < 19980128 by omega⟩⟩

end BihLaw.Findings.Bih2062
