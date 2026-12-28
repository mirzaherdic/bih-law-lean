import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2735: shortest ban on the activity for an air protection misdemeanour: 30 days (FBiH Zakon o zaštiti zraka čl. 78 st. 2; for responsible persons čl. 75, 76 st. 3) vs three months (FBiH Zakon o prekršajima čl. 32 st. 3)

Formalized in MH-2674, on the shape of BIH-1600.

**The air law** ("ZZZ"): Zakon o zaštiti zraka, Službene novine Federacije BiH 72/24 (13. 9. 2024), in force on the eighth day after publication
(čl. 83), 21. 9. 2024.
* čl. 78 st. 2: 'Za prekršaj iz stava (1) ovog člana obrtniku se može izreći i zaštitna mjera zabrane vršenja određene djelatnosti, a odgovornom licu
  da vrši određene poslove, za period koji nije kraći od 30 dana niti duži od šest mjeseci.'
* čl. 75: 'Za prekršaje iz člana 74. ovog Zakona mogu se izreći i sljedeće zaštitne mjere za period koji nije kraći od 30 dana niti duži od šest
  mjeseci: … b) zabrana odgovornom licu da vrši određene dužnosti.' Čl. 76 st. 3 says the same for the offences of its st. 1.
* čl. 1 st. 2: 'U zaštiti i poboljšanju kvaliteta zraka primjenjuju se i odredbe Zakona o zaštiti okoliša … i drugih propisa, osim ako ovim Zakonom
  nije drugačije propisano.'

**The misdemeanour law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 32 and 113 alone).
* čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
  djelatnost ili dužnost i ako sud utvrdi da … Zabrana kažnjenoj osobi da obavlja određene poslove može se izreći u trajanju od tri mjeseca do jedne
  godine, računajući od pravomoćnosti rješenja.'
* čl. 32 st. 2: 'Ako propisom kojim se određuje prekršaj nije drugačije određeno, zabrana odgovornoj osobi da obavlja određene poslove izriče se kada
  odgovorna osoba zloupotrijebi dužnost radi izvršenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The collision.** The ZZZ allows a ban of 45 days; the ZP allows none under three months. The forecast of new offences that ZP čl. 32 st. 3 also asks
for only narrows what the ZP allows, so it is left out and no open term is needed. Leaving the ban out, or a length in both ranges, honours both
(`shared_lengths`): the finding is that one law allows what the other forbids.

**Craftsman or responsible person.** A craftsman is a natural person (Zakon o obrtu 75/21 čl. 2 tač. b), so čl. 32 st. 3 covers them by its first
sentence: `conflict` rests on this case. The responsible person has st. 1 and 2, which give no length. That the second sentence of st. 3 covers them
too follows only from its words 'da obavlja određene poslove', those of st. 1 and 2; and st. 2 yields to the special law, if only on when the ban is
imposed. So their case is proved on that reading (`conflict_responsible`), and nothing collides on the other (`no_conflict_if_no_length`).

**Priority.** The ZZZ is the later law; the clause of ZP čl. 113 st. 2 points to the ZP. The rules point opposite ways
(`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law"). Two readings settle the pair for the ZZZ:
* čl. 113 st. 2 does not bind a later legislator (`settled_if_clause_not_prospective`), the doubt of BIH-1600;
* ZZZ čl. 1 st. 2 is a priority clause that reaches the penal provisions (`settled_if_air_clause_reaches_penalties`). Between two clauses only the
  later counts (`docs/method/conflicts.md`, "Two laws that each claim priority"). Taken here as not reaching them: it speaks of other regulations 'u
  zaštiti i poboljšanju kvaliteta zraka', and st. 1 names 'zaštita i upravljanje kvalitetom zraka' and 'kaznene odredbe' apart. The words do not decide.
-/

namespace BihLaw.Findings.Bih2735

inductive Offender where
  /-- 'obrtnik', a natural person. -/
  | craftsman
  /-- 'odgovorno lice u pravnom licu'. -/
  | responsible
  | otherNatural
  deriving Repr, DecidableEq

/-- A natural person whom the misdemeanour court finds responsible. -/
structure Case where
  offender : Offender
  /-- The offence is one for which the ZZZ provides the ban for this offender: čl. 78 st. 1 (craftsman), čl. 74 or 76 st. 1 (responsible person). -/
  airOffence : Bool
  /-- Committed 'vršeći takav poziv, djelatnost ili dužnost' (ZP čl. 32 st. 3). -/
  whilePerforming : Bool
  /-- At least 18 (ZP čl. 40 st. 1 does not list čl. 32 for minors). -/
  adult : Bool
  deriving Repr

/-- What the court does about the ban; its length in calendar days. -/
inductive Decision where
  | noBan
  | ban (days : Nat)
  deriving Repr, DecidableEq

def airAct : String := "Zakon o zaštiti zraka"
def misdemeanourAct : String := "Zakon o prekršajima"

def airSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := airAct, gazette := "Službene novine Federacije BiH 72/24", article }

def misdemeanourSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := misdemeanourAct,
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 32 st. 3" }

/-- The ZZZ's band: 30 days to six months. Six months have at least 181 days; the shortest count is used, so that nothing more is allowed than the
words give. -/
def AirBand (d : Decision) : Prop := d = .noBan ∨ ∃ n, d = .ban n ∧ 30 ≤ n ∧ n ≤ 181

/-- A necessary condition of the ZP's band: three months have at least 89 days, a year at most 366. -/
def GeneralBand (d : Decision) : Prop := ∀ n, d = .ban n → 89 ≤ n ∧ n ≤ 366

/-- ZZZ čl. 78 st. 2 (quoted above). Conditions: a craftsman, an offence of st. 1. Allowed: no ban, or one of 30 days to six months. -/
def airCraftsman : Norm Case Decision :=
  { source := airSource "čl. 78 st. 2"
    enacted := 20240921
    scope := fun c => c.offender = .craftsman ∧ c.airOffence = true
    deontic := .permission fun _ d => AirBand d }

/-- ZZZ čl. 75 tač. b and čl. 76 st. 3 (quoted above). Conditions: a responsible person, an offence of čl. 74 or 76 st. 1. The same band. -/
def airResponsible : Norm Case Decision :=
  { source := airSource "čl. 75, čl. 76 st. 3"
    enacted := 20240921
    scope := fun c => c.offender = .responsible ∧ c.airOffence = true
    deontic := .permission fun _ d => AirBand d }

/-- ZP čl. 113 st. 2: the ZP goes before the other laws of the Federation. -/
def clause (src : Source) : Prop := src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ misdemeanourAct

/-- ZP čl. 32 st. 3 (quoted above), with whether its second sentence gives a length for the responsible person too. Conditions: an adult natural
person who committed the offence while performing the activity or duty. Compliant: no ban, or one of three months to a year. -/
def limit (coversResponsible : Bool) : Norm Case Decision :=
  { source := misdemeanourSource
    enacted := 20140814
    scope := fun c => c.adult = true ∧ c.whilePerforming = true ∧ (c.offender = .responsible → coversResponsible = true)
    overrides := clause
    deontic := .duty fun _ d => GeneralBand d }

/-- A craftsman services cooling equipment with substances that deplete the ozone layer without the permit (ZZZ čl. 78 st. 1 tač. b, čl. 47). -/
def craftsman : Case := { offender := .craftsman, airOffence := true, whilePerforming := true, adult := true }

/-- The manager of a company whose plant exceeds the emission limits (ZZZ čl. 74 st. 1 tač. a, st. 3). -/
def manager : Case := { craftsman with offender := .responsible }

/-- 45 days are within the ZZZ's band and outside the ZP's. -/
theorem days45 : AirBand (.ban 45) ∧ ¬ GeneralBand (.ban 45) :=
  ⟨Or.inr ⟨45, rfl, by decide, by decide⟩, fun h => absurd (h 45 rfl).1 (by decide)⟩

/-- The ZP is reached by its clause, the ZZZ by its date: neither is settled over the other. Holds for either norm of the ZZZ. -/
theorem unsettled {a : Norm Case Decision} (r : Bool) (hj : a.source.jurisdiction = .fbih) (hr : a.source.rank = .law)
    (hact : a.source.act = airAct) (hen : a.enacted = 20240921) :
    ¬ Settled a (limit r) ∧ ¬ Settled (limit r) a := by
  have hne : a.source.act ≠ misdemeanourAct := by rw [hact]; decide
  refine ⟨fun h => h.2 .express (Or.inr ⟨⟨hj, hr, hne⟩, hj.symm, hr.symm⟩), fun h => h.2 .posterior ⟨hj, hr, hne, ?_, ?_⟩⟩
  · show (0 : Nat) < 20140814
    decide
  · show (20140814 : Nat) < a.enacted
    rw [hen]; decide

/-- The witness in words: a craftsman services cooling equipment without the permit of ZZZ čl. 47. ZZZ čl. 78 st. 2 lets the court ban them from the
activity for 45 days; ZP čl. 32 st. 3 allows no ban under three months. Holds whether or not čl. 32 st. 3 covers responsible persons. -/
theorem conflict_craftsman (r : Bool) : GenuineConflict airCraftsman (limit r) :=
  ⟨craftsman,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Offender.noConfusion h⟩,
      .ban 45, days45.1, days45.2⟩,
    unsettled r rfl rfl rfl rfl⟩

/-- The finding's theorem: the craftsman's case, with čl. 32 st. 3 kept to the persons its first sentence names. -/
theorem conflict : GenuineConflict airCraftsman (limit false) := conflict_craftsman false

/-- On the reading that čl. 32 st. 3, second sentence, gives the length for responsible persons too, the manager's ban of 45 days collides as well. -/
theorem conflict_responsible : GenuineConflict airResponsible (limit true) :=
  ⟨manager,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun _ => rfl⟩,
      .ban 45, days45.1, days45.2⟩,
    unsettled true rfl rfl rfl rfl⟩

/-! ## Controls -/

/-- If čl. 32 gives no length for responsible persons, nothing collides for them. -/
theorem no_conflict_if_no_length : ¬ GenuineConflict airResponsible (limit false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true (h.2.1.1.2.2 h.1.1.1)

/-- Bans of 89 to 181 days are within both bands as written here, so a court can honour both laws. -/
theorem shared_lengths (n : Nat) (h : 89 ≤ n ∧ n ≤ 181) : AirBand (.ban n) ∧ GeneralBand (.ban n) := by
  refine ⟨Or.inr ⟨n, rfl, by omega, h.2⟩, ?_⟩
  intro m hm
  injection hm with hm
  omega

/-- The ZP is not the narrower norm: it also covers persons who are no craftsmen. -/
theorem limit_not_special (r : Bool) (ov : Source → Prop) : ¬ MoreSpecific { limit r with overrides := ov } airCraftsman :=
  not_moreSpecific_of (t := { craftsman with offender := .otherNatural }) ⟨rfl, rfl, fun h => Offender.noConfusion h⟩
    (fun h => Offender.noConfusion h.1)

/-- Without an effective clause of the ZP the later ZZZ prevails, with or without a clause of its own. -/
theorem settled_without_clause (r : Bool) (ov ov' : Source → Prop) (hov : ¬ ov airCraftsman.source) :
    Settled { airCraftsman with overrides := ov' } { limit r with overrides := ov } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by show airAct ≠ misdemeanourAct; decide, by show (0 : Nat) < 20140814; decide,
    by show (20140814 : Nat) < 20240921; decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact limit_not_special r ov hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (show ¬ (20240921 : Nat) < 20140814 by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact hov h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (show ¬ Rank.law.Above .law by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- First reading not taken: čl. 113 st. 2 does not bind a later legislator. The ZZZ prevails. -/
theorem settled_if_clause_not_prospective (r : Bool) : Settled airCraftsman { limit r with overrides := fun _ => False } :=
  settled_without_clause r _ _ id

/-- Second reading not taken: ZZZ čl. 1 st. 2 reaches the penal provisions. It is then the later of two clauses, and the ZP's does not count against
the ZZZ. The ZZZ prevails. -/
theorem settled_if_air_clause_reaches_penalties (r : Bool) :
    Settled { airCraftsman with overrides := fun src => src.act ≠ airAct }
      { limit r with overrides := fun src => clause src ∧ src.act ≠ airAct } :=
  settled_without_clause r _ _ (fun h => h.2 rfl)

end BihLaw.Findings.Bih2735
