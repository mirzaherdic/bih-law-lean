import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1323: a fixed-term employment contract in Kanton 10: only for an end fixed in advance by objective reasons (K10 čl. 22 st. 4) vs with no reason required (FBiH čl. 22 st. 1)

Formalized in MH-1001. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o radu (Službene novine Federacije BiH
26/16, 89/18, 23/20, 44/22, 39/24; "FBiH").

* K10 čl. 22 st. 1: 'Ugovor o radu zaključuje se na neodređeno vrijeme, osim ako ovim Zakonom nije drukčije određeno.' St. 4: 'Ugovor o
  radu može se iznimno sklopiti na određeno vrijeme za zasnivanje radnog odnosa čiji je prestanak unaprijed utvrđen objektivnim
  razlozima koji su opravdani rokom, izvršenjem određenog posla ili nastupanjem određenog događaja.' St. 5: at most three years.
* FBiH čl. 22 st. 1: 'Ugovor o radu zaključuje se: a. na neodređeno vrijeme; b. na određeno vrijeme.' St. 3: 'Ugovor o radu na određeno
  vrijeme ne može se zaključiti za period duži od tri godine.'

**Readings.**
* K10 'može se iznimno' excludes other fixed-term contracts: st. 1 makes the indefinite term the rule unless the law itself provides
  otherwise.
* FBiH st. 1 allows both kinds without a condition; the only limits are in st. 3 and 4 (length, consecutive contracts).
* What an objective reason is, a court decides ('objektivnim razlozima koji su opravdani …'): an open term. The conflict is where the
  court finds none, so the theorem takes its absence as a hypothesis (`conflict`); where there is one nothing collides
  (`no_collision_if_reasons`).

**Priority (čl. 1 of both laws).** Both laws govern employment 'ako drugim zakonom ili međunarodnim ugovorom nije drugačije
(drukčije) određeno'. Decided in MH-1001: neither general labour law is a 'drugi zakon' for the other (reasons in
`BihLaw/Findings/Bih1320.lean`), so neither norm `yields`. The clause is encoded for what it does cover, a special law that regulates
the matter otherwise, as an exception to both norms. If the same words made both laws yield, the pair would still be unsettled
(`conflict_if_both_yield`); it is settled only if one law yields and the other does not (`Bih1320.settled_if_only_one_yields`).
Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: an employer and a worker with no earlier contract between them conclude an employment contract. Conduct: its term.
* K10 has its own basis for a fixed term for a trainee (čl. 32 st. 3) and a director (čl. 27 st. 2): 'osim ako ovim Zakonom nije
  drukčije određeno', exceptions to the K10 norm.
-/

namespace BihLaw.Findings.Bih1323

/-- An employer and a worker conclude their first employment contract, in Kanton 10. -/
structure Case where
  /-- A contract with a trainee (čl. 32 of both laws). -/
  trainee : Bool
  /-- A contract with a director (čl. 27 of both laws). -/
  director : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

/-- The term of the contract. -/
inductive Term where
  /-- 'na neodređeno vrijeme' -/
  | indefinite
  /-- 'na određeno vrijeme', in months -/
  | fixed (months : Nat)
  deriving Repr, DecidableEq

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- K10 čl. 22 st. 4: the end of the employment is fixed in advance by objective reasons. -/
def objectiveReasons : OpenTerm Case :=
  { term := "objektivnim razlozima koji su opravdani rokom, izvršenjem određenog posla ili nastupanjem određenog događaja"
    source := k10Src "čl. 22 st. 4"
    decidedBy := "the court deciding a dispute on the contract, or the labour inspector"
    why := "the law does not say which reasons are objective" }

/-- K10 čl. 22 st. 1 and 4 (quoted above): without objective reasons the contract is for an indefinite term.

Conditions encoded: no objective reasons fix the end in advance (open term). Exceptions: čl. 1, 27 st. 2 and 32 st. 3. -/
def cantonalIndefinite : Norm Case Term :=
  { source := k10Src "čl. 22 st. 4"
    enacted := 20220921
    scope := fun s => ¬ objectiveReasons.Holds s
    exceptions :=
      [specialLaw (k10Src "čl. 1"),
       { source := k10Src "čl. 27 st. 2", holds := fun s => s.director = true },
       { source := k10Src "čl. 32 st. 3", holds := fun s => s.trainee = true }]
    deontic := .duty fun _ c => c = .indefinite }

/-- FBiH čl. 22 st. 1 with st. 3 (quoted above): the contract may be for an indefinite term or a fixed one of up to three years.

Conditions encoded: an employment contract is concluded (the situation type). Exceptions: čl. 1, and čl. 32 st. 3 (a trainee's
contract is for a fixed term of at most a year). -/
def federalEither : Norm Case Term :=
  { source := fbihSrc "čl. 22 st. 1"
    scope := fun _ => True
    exceptions :=
      [specialLaw (fbihSrc "čl. 1"), { source := fbihSrc "čl. 32 st. 3", holds := fun s => s.trainee = true }]
    deontic := .permission fun _ c => match c with
      | .indefinite => True
      | .fixed m => m ≤ 36 }

/-- An ordinary worker. -/
def witness : Case := { trainee := false, director := false, specialLaw := false }

theorem collision (h : ¬ objectiveReasons.Holds witness) : Collide cantonalIndefinite federalEither witness := by
  refine ⟨⟨h, ?_⟩, ⟨trivial, ?_⟩, .fixed 12, ?_, ?_⟩
  · simp [cantonalIndefinite, specialLaw, witness]
  · simp [federalEither, specialLaw, witness]
  · show 12 ≤ 36; decide
  · intro hc; exact Term.noConfusion hc

/-- A shop in Kupres and a worker conclude a contract of one year for permanent work; nothing but the wish of the employer fixes the
end. **If** the court finds no objective reason, the cantonal law does not allow the contract, and the federal law does. -/
theorem conflict (h : ¬ objectiveReasons.Holds witness) : GenuineConflict cantonalIndefinite federalEither :=
  ⟨witness, collision h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if 'drugim zakonom' in čl. 1 reached the other labour law in both laws, each would yield to the other and the conflict
would stand. -/
theorem conflict_if_both_yield (h : ¬ objectiveReasons.Holds witness) :
    GenuineConflict { cantonalIndefinite with yields := fun src => src.jurisdiction = .fbih }
      { federalEither with yields := fun src => src.jurisdiction = .canton "10" } :=
  ⟨witness, collision h, fun h => h.2 .express (Or.inl rfl), fun h => h.2 .express (Or.inl rfl)⟩

/-- Control: with an objective reason both laws allow the fixed term and nothing collides. -/
theorem no_collision_if_reasons (s : Case) (h : objectiveReasons.Holds s) : ¬ Collide cantonalIndefinite federalEither s :=
  fun hc => hc.1.1 h

end BihLaw.Findings.Bih1323
