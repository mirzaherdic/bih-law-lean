import BihLaw.Defeasible

/-!
# BIH-2164 (rejected): juvenile imprisonment after the prisoner turns 23: the rest is served in a prison for adults (FBiH Krivični zakon čl. 113 st. 1) vs the prisoner may stay until 25 to finish school or when at most six months remain (FBiH Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku čl. 177 st. 2)

"The code": Krivični zakon Federacije Bosne i Hercegovine, 36/03 to 58/25; its čl. 10, 14 and 113 st. 1 are the wording of 58/25. "The special law":
Službene novine Federacije BiH 7/14, 74/20. Formalized in MH-1607.

* Code čl. 113 st. 1, third sentence: "Prema osobi koja je navršila 23 godine života prije kraja izdržavanja kazne ostatak kazne se izvršava u
  kazneno-popravnoj ustanovi za odrasle."
* Special law čl. 177 st. 2: "Izuzetno, u kazneno-popravnom zavodu za maloljetnike osuđeni može ostati i nakon što je navršio 23. godinu, ako je to
  potrebno radi završavanja školovanja ili stručnog osposobljavanja, ili ako ostatak neizdržane kazne nije veći od šest mjeseci, ali najduže do
  navršene 25. godine."

**The code's own exception reaches čl. 113 st. 1.**
* Code čl. 14 st. 2: "Odredbe općeg dijela ovog zakona primjenjuju se prema djeci starijoj od 14 godina i mlađim punoljetnim osobama, osim ako posebnim
  zakonom nije drukčije propisano." Čl. 113 stands in the general part.
* A prisoner of 23 is still such a person, since the age counts at the time of the offence. Code čl. 10 says so of the whole code: "Prema djeci koja su
  u vrijeme učinjenja krivičnog djela starija od 14 godina i prema mlađim punoljetnim osobama primjenjuje se ovaj zakon ako posebnim zakonom nije
  drukčije propisano"; čl. 2 st. 13 defines the young adult by the age at the time of the offence. Juvenile imprisonment is imposed only for offences
  of such persons.
* The special law says the same from its side: the code applies "ako ovim zakonom nije drugačije propisano" (čl. 11).

**58/25 does not take the exception back.** The later sentence and the clause come from one amending act, which also deleted the code's chapter on juveniles
(čl. 79 to 109) and left the matter to the special law. The sentence keeps its use: it governs everyone over 23 whom čl. 177 st. 2 does not let stay
(`sentence_not_empty`).

So the clause is an `Exception` of the code's norm (a carve-out 'osim ako' inside the later act itself), and the norm does not govern the prisoner whom čl.
177 st. 2 lets stay (`not_genuine`). The special law is also strictly narrower (`narrower`).

**Control.** Without the clause the pair would be a later general rule against an earlier special one, a genuine conflict (`conflict_without_clause`). The same
holds in the framework if the clause is written only as `yields`, because `posterior` then still points to the code (`unsettled_if_only_yields`); that
rule presumes that the later act meant to displace the earlier one, which this one says it does not.

Modelling choice: `enacted` of the code's sentence is the day 58/25 was published (1 August 2025). It entered into force no earlier; only the order against
the special law matters, and the controls hold for every later day.
-/

namespace BihLaw.Findings.Bih2164

open BihLaw

/-- A person convicted to juvenile imprisonment. -/
structure Prisoner where
  /-- serves juvenile imprisonment -/
  juvenilePrison : Bool
  /-- completed years -/
  age : Nat
  /-- staying is needed to finish school or training -/
  finishing : Bool
  /-- what is left of the sentence, in months -/
  remaining : Nat
  deriving Repr

/-- Where the rest is served. -/
inductive Place where
  | juveniles
  | adults
  deriving DecidableEq, Repr

def specialSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article := "čl. 177 st. 2" }

def codeSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article }

/-- Special law čl. 177 st. 2 (quoted above). Conditions encoded: juvenile imprisonment, not yet served; 23 completed, not 25; finishing school or training, or at
most six months left. Allowed: staying in the prison for juveniles. -/
def mayStay : Norm Prisoner Place :=
  { source := specialSource
    enacted := 20140206
    scope := fun p => p.juvenilePrison = true ∧ 0 < p.remaining ∧ 23 ≤ p.age ∧ p.age < 25 ∧ (p.finishing = true ∨ p.remaining ≤ 6)
    deontic := .permission fun _ d => d = .juveniles }

/-- Code čl. 113 st. 1, third sentence (quoted above), without the clause, in force on day `d`. Conditions encoded: juvenile imprisonment, not yet served;
23 completed. Compliant: the prison for adults. -/
def adultPrisonBare (d : Nat) : Norm Prisoner Place :=
  { source := codeSource "čl. 113 st. 1"
    enacted := d
    scope := fun p => p.juvenilePrison = true ∧ 0 < p.remaining ∧ 23 ≤ p.age
    deontic := .duty fun _ d => d = .adults }

/-- The clause of code čl. 14 st. 2 and čl. 10 (quoted above): the special law provides otherwise for the prisoner. -/
def clause : Exception Prisoner :=
  { source := codeSource "čl. 14 st. 2", holds := mayStay.scope }

/-- Code čl. 113 st. 1, third sentence, with the exception of čl. 14 st. 2. -/
def adultPrison : Norm Prisoner Place :=
  { adultPrisonBare 20250801 with exceptions := [clause] }

/-- The rejection: whomever čl. 177 st. 2 lets stay, the code itself leaves to the special law. -/
theorem not_genuine : ¬ GenuineConflict mayStay adultPrison := by
  intro ⟨p, h⟩
  exact not_genuine_of_defeated (Or.inr ⟨clause, by simp [adultPrison], h.1.1.1⟩) h

/-- Twenty-three, not at school, eight months left. -/
def longRest : Prisoner := { juvenilePrison := true, age := 23, finishing := false, remaining := 8 }

/-- The code's sentence keeps a use: it governs a prisoner of 23 with eight months left who is not at school. -/
theorem sentence_not_empty : adultPrison.applies longRest := by
  refine ⟨⟨rfl, by decide, by decide⟩, ?_⟩
  intro e he
  simp only [adultPrison, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  rcases h.2.2.2.2 with h | h
  · exact Bool.false_ne_true h
  · exact absurd h (by decide)

/-- The special law's rule is also the strictly narrower one. -/
theorem narrower (d : Nat) : PrevailsBy .specialis mayStay (adultPrisonBare d) :=
  ⟨rfl, rfl, fun _ h => ⟨h.1, h.2.1, h.2.2.1⟩, longRest, ⟨rfl, by decide, by decide⟩, fun h => by
    rcases h.2.2.2.2 with h | h
    · exact Bool.false_ne_true h
    · exact absurd h (by decide)⟩

/-! ## Controls -/

/-- Just 23, four months left. -/
def witness : Prisoner := { juvenilePrison := true, age := 23, finishing := false, remaining := 4 }

theorem collide_bare (d : Nat) : Collide mayStay (adultPrisonBare d) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, by decide, Or.inr (by decide)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, .juveniles, rfl, fun h => Place.noConfusion h⟩

theorem code_later (d : Nat) (h : 20140206 < d) : PrevailsBy .posterior (adultPrisonBare d) mayStay :=
  ⟨rfl, rfl, by show (codeSource "čl. 113 st. 1").act ≠ specialSource.act; decide, by decide, h⟩

/-- Without the clause: an earlier special law against a later general one. -/
theorem conflict_without_clause (d : Nat) (h : 20140206 < d) : GenuineConflict mayStay (adultPrisonBare d) :=
  ⟨witness, collide_bare d, unsettled_specialis_posterior (narrower d) (code_later d h)⟩

/-- The clause as `yields` alone does not settle the pair in the framework: `posterior` still points to the code. -/
theorem unsettled_if_only_yields (d : Nat) (h : 20140206 < d) :
    ¬ Settled mayStay { adultPrisonBare d with yields := fun src => src = specialSource } :=
  fun hs => hs.2 .posterior (code_later d h)

end BihLaw.Findings.Bih2164
