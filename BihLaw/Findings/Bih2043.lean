import BihLaw.Defeasible

/-!
# BIH-2043 (rejected): time for the decision on a reported change that needs an inspection or survey on the ground (FBiH Zakon o premjeru i katastru nekretnina čl. 176 st. 2–3; FBiH Zakon o upravnom postupku čl. 216 st. 2)

* Zakon o premjeru i katastru nekretnina (PKN; 22/84 to 61/22) čl. 176 st. 2: reports of changes 'za koje je potreban uviđaj ili snimanje na terenu, a primljene
  su do 30. septembra tekuće godine', the municipal administration 'uzima u postupak i donosi rješenje … u roku od 90 dana od dana podnesene
  prijave'. St. 3: those 'primljene poslije 30. septembra … riješiće se do 31. maja naredne godine'.
* Zakon o upravnom postupku (ZUP; 2/98, 48/99, 61/22) čl. 216 st. 2: 'U ostalim slučajevima … nadležni organ je dužan donijeti rješenje i dostaviti ga
  stranci najkasnije u roku od 60 dana, ako posebnim propisom nije određen kraći rok.'
* ZUP čl. 3: 'U upravnim oblastima za koje je federalnim zakonom propisan poseban postupak, postupa se po odredbama tog zakona, s tim da se po
  odredbama ovog zakona postupa u svim pitanjima koja nisu uređena posebnim zakonom.'

Formalized in MH-1472. The PKN is read as a permission to decide up to its limit, as in BIH-1150; two ceilings never clash as duties.

**ZUP čl. 3 leaves the question to the PKN** (`not_genuine`, whatever the dates of the provisions).
* *A federal law.* The PKN is a law of the former Republic kept in force by the FBiH Constitution čl. IX.5 st. 1. The Federation's Parliament
  treats it as its own: the land registers law (19/03, after the ZUP) čl. 93 has its provisions 'ostaju na snazi' except those on registering rights, and
  61/22 amended it.
* *A special procedure.* PKN čl. 3: the cadastre is maintained 'na način i po postupku utvrđenom ovim zakonom'; čl. 171–177 regulate the report, the
  survey, the 'prijavni list' and the decision with its time limits.
* *A question it regulates.* The time for the decision is regulated by čl. 176 itself.
* ZUP čl. 2 allows a special federal law to regulate a single question otherwise where that is necessary: a survey on the ground in winter is
  such a case. Čl. 216 is not among the 'osnovna načela' (part one, chapter I); čl. 14 there asks for speed 'ali tako da se pribavi sve što je
  potrebno', and čl. 11 st. 3 ties the appeal for silence to the 'određeni rok', whichever it is.
* ZUP čl. 304 st. 1 ends the application of 'drugih propisa o upravnom postupku'. The PKN is a law on the cadastre, not on administrative procedure.

**The clause 'ako posebnim propisom nije određen kraći rok'** keeps its work: 'posebni propis' is any regulation, a cantonal law or a bylaw included, and
such a regulation may only shorten the time (BIH-1150, a cantonal law). It does not say that čl. 3 stops at time limits.

**The other reading.** Čl. 216 speaks of a 'kraći rok' where čl. 202 st. 5 speaks of a 'drugi rok' and čl. 227 st. 1 of a time 'drugačije određeno'. If that contrast shut out
longer periods of special federal laws too, čl. 3 would not reach this question, and an earlier special law would stand against a later general one:
the pair would be open (`conflict_if_closed`).
-/

namespace BihLaw.Findings.Bih2043

open BihLaw

/-- A matter before a municipal body on a party's request, where a decision needs an examination or not. -/
inductive Matter where
  /-- a report of PKN čl. 171 st. 1 (not of a change of ownership) that needs an inspection or survey on the ground, where a real property cadastre
  is established (čl. 198 st. 2); `afterSeptember`: received after 30 September; `daysToMay`: days from the report to 31 May of the next year -/
  | cadastralReport (afterSeptember : Bool) (daysToMay : Nat)
  /-- any other matter; `examination`: a special examination procedure or another reason of čl. 216 st. 1 rules out a decision without delay -/
  | other (examination : Bool)
  deriving DecidableEq, Repr

/-- The days, counted from the report or request, on which the decision is made and served. -/
structure Timing where
  decided : Nat
  served : Nat
  order : decided ≤ served

/-- PKN čl. 176: 90 days (st. 2), or until 31 May (st. 3). -/
def limit : Matter → Nat
  | .cadastralReport false _ => 90
  | .cadastralReport true d => d
  | .other _ => 0

/-- PKN čl. 176 st. 2 and 3 (quoted above). In force 19. 7. 1984 (22/84 of 11. 7. 1984, čl. 212); 36/90 added only st. 4. -/
def cadastreTime : Norm Matter Timing :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o premjeru i katastru nekretnina",
        gazette := "Službeni list SRBiH 22/84, 12/87, 26/90, 36/90; Službeni list RBiH 4/93, 13/94 (not applied); Službene novine Federacije BiH 61/22",
        article := "čl. 176 st. 2–3" }
    enacted := 19840719
    scope := fun m => ∃ a d, m = .cadastralReport a d
    deontic := .permission fun m t => t.decided ≤ limit m }

/-- The decision cannot be made without delay: ZUP čl. 216 st. 2 ('u ostalim slučajevima'). An inspection or survey on the ground is such a case. -/
def NeedsExamination : Matter → Prop
  | .cadastralReport _ _ => True
  | .other e => e = true

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZUP čl. 3 (quoted above): a question a special procedure of a federal law regulates, here the time for a decision on a cadastral report. -/
def specialProcedure : Exception Matter :=
  { source := zup "čl. 3", holds := fun m => ∃ a d, m = .cadastralReport a d }

/-- ZUP čl. 216 st. 2 (quoted above): decided and served within 60 days. `es`: what čl. 3 takes out. -/
def sixtyDays (date : Nat) (es : List (Exception Matter)) : Norm Matter Timing :=
  { source := zup "čl. 216 st. 2"
    enacted := date
    scope := NeedsExamination
    exceptions := es
    deontic := .duty fun _ t => t.decided ≤ 60 ∧ t.served ≤ 60 }

/-- **BIH-2043 is no genuine conflict**: čl. 3 leaves the time of these decisions to the PKN, whichever provision is the younger. -/
theorem not_genuine (date : Nat) : ¬ GenuineConflict cadastreTime (sixtyDays date [specialProcedure]) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨specialProcedure, List.mem_singleton.2 rfl, h.1.1.1⟩) h

/-- The ZUP keeps every other matter that needs an examination. -/
theorem others_keep_sixty_days (date : Nat) : (sixtyDays date [specialProcedure]).applies (.other true) :=
  ⟨rfl, fun e he => by
    cases List.mem_singleton.1 he
    exact fun ⟨_, _, h⟩ => Matter.noConfusion h⟩

theorem more_specific (date : Nat) : MoreSpecific cadastreTime (sixtyDays date []) := by
  refine ⟨?_, .other true, rfl, fun ⟨_, _, h⟩ => Matter.noConfusion h⟩
  intro m ⟨a, d, h⟩
  subst h
  exact trivial

/-- Reported on 1 March, decided and served on 20 May, the 80th day: in time under PKN čl. 176 st. 2, late under ZUP čl. 216 st. 2. -/
theorem collide_without_art3 (date : Nat) : Collide cadastreTime (sixtyDays date []) (.cadastralReport false 456) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨_, _, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨80, 80, Nat.le_refl _⟩, (by decide : (80 : Nat) ≤ 90), fun h => absurd h.1 (by decide)⟩

/-- What the rejection rests on: did čl. 3 not reach time limits longer than those of čl. 216, the earlier special law would stand against the
later general one (ZUP in force 28. 1. 1998). -/
theorem conflict_if_closed : GenuineConflict cadastreTime (sixtyDays 19980128 []) :=
  ⟨_, collide_without_art3 _,
    unsettled_specialis_posterior ⟨rfl, rfl, more_specific _⟩
      ⟨rfl, rfl, by simp [cadastreTime, sixtyDays, zup], show 0 < 19840719 by decide, show 19840719 < 19980128 by decide⟩⟩

end BihLaw.Findings.Bih2043
