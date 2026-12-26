import BihLaw.Defeasible

/-!
# BIH-1937, cross-check (MH-1747)

Second formalization, written without reading `BihLaw.Findings.Bih1937` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1747 and the text in `corpus/`.

**The law** (Zakon o državljanstvu Federacije BiH, 34/16). Čl. 31 st. 1: "Zahtjev za utvrđivanje državljanstva Federacije može
se podnijeti za umrlo lice čije državljanstvo nije upisano u matičnu knjigu rođenih ili knjigu državljana ako ta činjenica
predstavlja osnov za ostvarivanje nekog nasljednog ili drugog prava zasnovanog na zakonu za srodnike umrlog lica ili drugo lice
koje ima neposredan pravni interes zasnovan na zakonu, što se bliže uređuje propisom iz člana 48. ovog zakona." St. 2: it is
filed with the service that keeps the deceased's register of births. Nothing on the place or the day of death or on residence.

**The rulebook** (85/16, issued under čl. 48 st. 1). Čl. 54 st. 2: "Odredba člana 31. Zakona iz stava (1) ovog člana odnosi se na
lice koje je rođeno na teritoriji Federacije Bosne i Hercegovine i umrlo nakon stupanja na snagu Zakona (5.5.2016. godine) na
teritoriji Federacije Bosne i Hercegovine, koje je imalo posljednje prijavljeno prebivalište u Federaciji Bosne i Hercegovine, a
kojem je propušteno da se upiše činjenica državljanstva … u matičnoj knjizi rođenih koja se vodi u Federaciji". St. 4 tač. c: the
applicant must attach "izvod iz matične knjige umrlih ili potvrda o smrti, kao dokaz da je lice umrlo u Federaciji nakon 5.5.2016.
godine". St. 5: granted or refused by the conditions and that evidence; st. 7 with čl. 44: refused.

**Priority.** 'Što se bliže uređuje propisom iz člana 48.' lets the rulebook regulate the matter in detail ('bliže'). It does not
say that the law gives way to the rulebook, so it is no `yields`; a reader who took it as leave to narrow the circle of the
deceased would see no conflict. The law's own words name the deceased ('umrlo lice čije državljanstvo nije upisano') without limit.
-/

namespace BihLaw.Findings.Bih1937CrossCheck

open BihLaw

/-- An application to establish the Federation's citizenship of a deceased person. -/
structure Situation where
  /-- the citizenship is entered neither in the register of births nor in the book of citizens -/
  citizenshipNotEntered : Bool
  /-- it is the basis of an inheritance or other statutory right of the relatives, or of another person with a direct legal
  interest based on a law, and the applicant is one of them -/
  legalInterest : Bool
  /-- the service applied to keeps the deceased's register of births (law čl. 31 st. 2, rulebook čl. 54 st. 3) -/
  registerKeptByService : Bool
  /-- the deceased did acquire the Federation's citizenship under the law, and the parents' citizenship is proved -/
  acquiredCitizenship : Bool
  bornInFederation : Bool
  diedInFederation : Bool
  /-- day of death, `YYYYMMDD` -/
  dayOfDeath : Nat
  /-- last registered residence in the Federation -/
  lastResidenceInFederation : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- the application is made and the citizenship is established on it -/
  | establishedOnApplication
  /-- the application is refused, or not admitted -/
  | refused
  deriving DecidableEq, Repr

/-- The persons to whom čl. 54 st. 2 confines čl. 31 of the law. -/
def WithinRulebook (s : Situation) : Prop :=
  s.bornInFederation = true ∧ s.diedInFederation = true ∧ 20160505 < s.dayOfDeath ∧ s.lastResidenceInFederation = true

/-- Law čl. 31 st. 1 and 2: the application may be made, and with it the citizenship of one who acquired it established. -/
def law : Permission Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 34/16"
      article := "čl. 31 st. 1" }
  applies s := s.citizenshipNotEntered = true ∧ s.legalInterest = true ∧ s.registerKeptByService = true ∧
    s.acquiredCitizenship = true
  allows _ c := c = .establishedOnApplication

/-- Rulebook čl. 54 st. 2, 4 tač. c, 5 and 7: for a deceased person whose citizenship was not entered, it is established only
within the limits of st. 2. -/
def rulebook : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana"
      gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25"
      article := "čl. 54 st. 2; čl. 54 st. 4 tač. c" }
  applies s := s.citizenshipNotEntered = true ∧ s.registerKeptByService = true
  compliant s c := c = .establishedOnApplication → WithinRulebook s

def lawNorm : Norm Situation Conduct := { law.toNorm with enacted := 20160505 }
def rulebookNorm : Norm Situation Conduct := { rulebook.toNorm with enacted := 20161029 }

/-- Born in Tuzla, last residence in Tuzla, died on 1 March 2020 in a hospital abroad. -/
def witness : Situation :=
  { citizenshipNotEntered := true, legalInterest := true, registerKeptByService := true, acquiredCitizenship := true
    bornInFederation := true, diedInFederation := false, dayOfDeath := 20200301, lastResidenceInFederation := true }

/-- A citizen of the Federation, born and resident in Tuzla, dies abroad in 2020; the citizenship was never entered in the
register kept in Tuzla, and an heir needs it for an inheritance. The law lets the heir have it established; the rulebook
forbids it, because the death was not in the Federation. The death is after both acts, so no question of retroactivity arises. -/
theorem conflict : GenuineConflict lawNorm rulebookNorm := by
  refine ⟨witness, ⟨?_, ?_, .establishedOnApplication, rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [lawNorm, Permission.toNorm, law, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [rulebookNorm, Duty.toNorm, rulebook, witness])
  · intro h
    have h' := (h rfl).2.1
    simp [witness] at h'

/-- The law, being higher, is the norm to apply there. -/
theorem law_prevails : PrevailsBy .superior lawNorm rulebookNorm :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Control: for the persons of čl. 54 st. 2 nothing collides. -/
theorem no_collision_within (s : Situation) (h : WithinRulebook s) : ¬ Collide lawNorm rulebookNorm s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn (fun _ => h)

end BihLaw.Findings.Bih1937CrossCheck
