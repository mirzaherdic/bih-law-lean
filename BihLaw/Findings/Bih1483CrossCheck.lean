import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1483, cross-check (MH-1364)

Second formalization, written without reading `BihLaw.Findings.Bih1483` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1364 and the texts in `corpus/`:

* ZUP: Zakon o unutarnjim poslovima Kantona Središnja Bosna (3/97 … 4/05, amendments applied by the project);
* ZDS: Zakon o državnoj službi u Federaciji Bosne i Hercegovine, which Zakon o preuzimanju … (Službene novine
  Srednjobosanskog kantona 7/11) čl. 1 takes over "kao kantonalni zakon" and čl. 2 applies "u kantonalnim i općinskim
  organima državne službe". So both norms are cantonal laws. The law taken over is the text before 4/12; the
  provisions used here read the same in it (4/12 only renumbered čl. 52 st. 4 as st. 2).

**The texts.**

* ZUP čl. 61 st. 2: "U slučajevima iz točaka 1 do 5 ovog članka radni odnos prestaje danom uručenja rješenja o prestanku
  radnog odnosa." St. 1 names the five cases, for an authorised official (čl. 26 st. 2).
* ZUP čl. 71: "Prigovor koji se podnosi na rješenje kojim se odlučuje o pravima i dužnostima djelatnika ne odlaže izvršenje
  rješenja."
* ZDS čl. 52 st. 1: "Državnog službenika razrješava rukovodilac organa državne službe, prema prethodno pribavljenom
  mišljenju Agencije, sa izuzetkom člana 51., stav 1., tačka h) ovog zakona."
* ZDS čl. 52 st. 2: the civil servant "može, u roku od 15 dana od prijema odluke o razrješenju, podnijeti žalbu Odboru za
  žalbe. Žalba odlaže izvršenje odluke o razrješenju."

**Who.** ZDS čl. 5 st. 6 leaves out "pripadnike policije"; the Zakon o policijskim službenicima (12/06) čl. 137 ended the
ZUP provisions on what it regulates for police officials. Both norms are therefore about staff of the Ministry who are
civil servants and not police officials.

**Priority.** ZUP čl. 55 applies the laws on employment in the cantonal administration to the Ministry's staff "ako zakonom
nije drugačije propisano": a different rule of the ZUP goes first (`overrides`). ZDS čl. 47 applies "ostali zakoni" on
employment to a civil servant "osim ako ovim zakonom nije drugačije utvrđeno": a different rule of the ZDS goes first
(`overrides`), and the ZDS became cantonal law later (2 July 2011). The rules point in opposite directions, so neither
law is settled over the other. ZDS čl. 76 st. 2 only asks for contrary provisions to be harmonised; it repeals none.

**Reading.** The exception for čl. 51 tač. h in st. 1 may belong to the Agency's opinion or to the whole sentence; it is written
here as an exception to the suspensive appeal, the reading less favourable to a conflict. Whether the ground of čl. 61 is
itself allowed beside ZDS čl. 51 is another question (BIH-1482); čl. 52 st. 2 speaks of any decision on dismissal.
-/

namespace BihLaw.Findings.Bih1483CrossCheck

open BihLaw

def interiorLaw : String := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"

def civilServiceLaw : String := "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine"

/-- ZUP čl. 61 st. 1: the five cases. -/
inductive Ground where
  | p1_specialConditionsLost | p2_refusesPost | p3_refusesLawfulOrder | p4_otherWorkWithoutApproval | p5_poorResults
  deriving DecidableEq

/-- An employee of the SBK Ministry of Internal Affairs served with a decision ending the employment. Days are numbered. -/
structure Situation where
  /-- ZDS čl. 1 st. 2 -/
  civilServant : Bool
  /-- ZDS čl. 5 st. 6; Zakon o policijskim službenicima čl. 2, 137 -/
  policeOfficial : Bool
  /-- ZUP čl. 26 st. 2, 3 -/
  authorisedOfficial : Bool
  /-- the case of ZUP čl. 61 st. 1 the decision rests on, if any -/
  ground : Option Ground
  /-- the dismissal is for two negative ratings in a row (ZDS čl. 51 tač. h) -/
  twoNegativeRatings : Bool
  served : Nat
  /-- the day an appeal is lodged with the Odbor za žalbe, if one is -/
  appealed : Option Nat
  /-- the day that appeal is decided -/
  appealDecided : Nat

/-- What the Ministry does: on which days it keeps the person employed. -/
structure Conduct where
  employedOn : Nat → Bool

/-- ZUP čl. 61 st. 2: the employment ends on the day of service, so on no later day is the person employed. -/
def endsOnService : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := interiorLaw
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05"
        article := "čl. 61 st. 2" }
    enacted := 19970314
    scope := fun s => s.authorisedOfficial = true ∧ s.policeOfficial = false ∧ s.ground.isSome = true
    overrides := fun src => src.act = civilServiceLaw
    deontic := .duty fun s c => ∀ d, s.served < d → c.employedOn d = false }

/-- ZDS čl. 52 st. 2: an appeal lodged within 15 days of service delays the decision, so from the appeal until it is decided the
civil servant stays employed. -/
def appealDelays : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := civilServiceLaw
        gazette := "Službene novine Srednjobosanskog kantona 7/11"
        article := "čl. 1 (ZDS čl. 52 st. 2)" }
    enacted := 20110702
    scope := fun s => s.civilServant = true ∧ s.policeOfficial = false ∧
      ∃ d, s.appealed = some d ∧ s.served ≤ d ∧ d ≤ s.served + 15
    exceptions :=
      [{ source :=
          { jurisdiction := .canton "Srednjobosanski", rank := .law
            act := civilServiceLaw
            gazette := "Službene novine Srednjobosanskog kantona 7/11"
            article := "čl. 1 (ZDS čl. 52 st. 1)" }
         holds := fun s => s.twoNegativeRatings = true }]
    overrides := fun src => src.act = interiorLaw
    deontic := .duty fun s c =>
      ∀ a, s.appealed = some a → ∀ d, a ≤ d → d < s.appealDecided → c.employedOn d = true }

/-- ZUP čl. 55 points to the interior law; the later date and ZDS čl. 47 point to the civil service law. -/
theorem unsettled : ¬ Settled endsOnService appealDelays ∧ ¬ Settled appealDelays endsOnService :=
  ⟨fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩,
   fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- They collide whenever the appeal is still undecided on some day after both service and appeal. -/
theorem collide {s : Situation} {a : Nat} (ha : endsOnService.applies s) (hb : appealDelays.applies s)
    (hap : s.appealed = some a) (h1 : s.served + 1 < s.appealDecided) (h2 : a + 1 < s.appealDecided) :
    Collide endsOnService appealDelays s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨hc1, hc2⟩
  have hoff := hc1 (max s.served a + 1) (by omega)
  have hon := hc2 a hap (max s.served a + 1) (by omega) (by omega)
  rw [hoff] at hon
  cases hon

/-- A civil servant of the Ministry who is an authorised official but no police official refuses the work of the post. The
decision is served on day 100, the appeal is lodged on day 105 and decided on day 135. -/
def witness : Situation :=
  { civilServant := true, policeOfficial := false, authorisedOfficial := true, ground := some .p2_refusesPost
    twoNegativeRatings := false, served := 100, appealed := some 105, appealDecided := 135 }

/-- On day 110 the ZUP says the employment has ended and the ZDS that the dismissal is not yet carried out. -/
theorem conflict : GenuineConflict endsOnService appealDelays := by
  refine ⟨witness, collide (a := 105) ⟨⟨rfl, rfl, rfl⟩, ?_⟩ ⟨⟨rfl, rfl, 105, rfl, by decide, by decide⟩, ?_⟩ rfl
    (by decide) (by decide), unsettled⟩
  · intro e he
    cases he
  · intro e he
    simp only [appealDelays, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [witness]

/-- Without an appeal in time the ZDS rule does not govern and nothing collides. -/
theorem no_conflict_without_appeal (s : Situation) (h : s.appealed = none) :
    ¬ GenuineConflictAt endsOnService appealDelays s := by
  intro ⟨⟨_, ⟨⟨_, _, d, hd, _⟩, _⟩, _⟩, _⟩
  rw [h] at hd
  cases hd

end BihLaw.Findings.Bih1483CrossCheck
