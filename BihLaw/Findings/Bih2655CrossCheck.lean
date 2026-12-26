import BihLaw.Defeasible

/-!
# BIH-2655, second formalization (MH-2304)

Written from the claim and the corpus text only, before the first module was opened.

Zeničko-dobojski kanton ends the mandate of a rector, vice-rector or college director on the day any criminal
conviction becomes final. The FBiH Krivični zakon lets no legal consequence follow a conviction to a fine, a judicial
admonition or a suspended sentence, or one that releases the offender from punishment.
-/

namespace BihLaw.Findings.Bih2655CrossCheck

/-- The office the convicted person holds. -/
inductive Office where
  | rector
  | viceRector
  | collegeDirector
  | other
  deriving DecidableEq

/-- What the court imposed for the offence as the main sanction (KZ čl. 41, 62, 117 st. 2). -/
inductive Sanction where
  | prison
  | longTermPrison
  | fine
  | judicialAdmonition
  | suspendedSentence
  | releasedFromPunishment
  deriving DecidableEq

structure Situation where
  /-- The institution is in the area of Zeničko-dobojski kanton (Zakon o visokom obrazovanju čl. 1). -/
  institutionInCanton : Bool
  office : Office
  /-- The mandate is still running when the judgment becomes final. -/
  mandateRunning : Bool
  /-- A court judgment convicts the office holder of a criminal offence. -/
  convicted : Bool
  judgmentFinal : Bool
  /-- The offence is laid down by a law in the Federation (KZ čl. 14 st. 1). -/
  offenceUnderFederationLaw : Bool
  sanction : Sanction

/-- What happens to the mandate because of the conviction. Other grounds for ending it are not this conduct. -/
inductive Conduct where
  | mandateEndsForConviction
  | mandateContinues
  deriving DecidableEq

/-- Zakon o visokom obrazovanju čl. 62 st. 1 tač. e: "Rektoru, prorektoru i direktoru visoke škole prestaje mandat: …
e) danom pravosnažnosti sudske presude kojom je osuđen za krivično djelo." The item (inserted by 5/25) names no kind of
offence and no kind or length of sentence. No clause of the law yields to the criminal law. `enacted`: 5/25,
in force 15 April 2025. -/
def mandateEnds : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Zeničko-dobojski"
    rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26"
    article := "čl. 62 st. 1 tač. e" }
  enacted := 20250415
  scope s := s.institutionInCanton = true ∧
    (s.office = .rector ∨ s.office = .viceRector ∨ s.office = .collegeDirector) ∧
    s.mandateRunning = true ∧ s.convicted = true ∧ s.judgmentFinal = true
  deontic := .duty fun _ c => c = .mandateEndsForConviction

/-- The sanctions after which KZ čl. 117 st. 2 lets no legal consequence follow. -/
def Sanction.excludesConsequences : Sanction → Prop
  | .prison | .longTermPrison => False
  | .fine | .judicialAdmonition | .suspendedSentence | .releasedFromPunishment => True

/-- KZ FBiH čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana
kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne."

* Čl. 118 st. 1 tač. a: such a consequence is "prestanak vršenja određenih poslova ili funkcija u organima vlasti, trgovačkim
  društvima ili u drugim pravnim osobama"; a higher education institution is an 'ustanova', a legal person (čl. 2 st. 18).
* Čl. 119 st. 1: the consequences "nastupaju danom pravosnažnosti presude", the very day čl. 62 names.
* Čl. 14 st. 1: the general part applies "prema učiniteljima svih krivičnih djela propisanih zakonima u Federaciji".

The special rule of čl. 382b st. 10 concerns bribery and bodies financed at the level of the Federation, and makes no
exception from st. 2. `enacted`: 1 August 2003 (čl. 421). -/
def noConsequence : Norm Situation Conduct where
  source := {
    jurisdiction := .fbih
    rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := "čl. 117 st. 2; čl. 118 st. 1 tač. a" }
  enacted := 20030801
  scope s := s.convicted = true ∧ s.judgmentFinal = true ∧ s.offenceUnderFederationLaw = true ∧
    s.sanction.excludesConsequences
  deontic := .duty fun _ c => c ≠ .mandateEndsForConviction

/-- A serving rector finally sentenced to a fine for an offence of the Krivični zakon FBiH. -/
def witness : Situation where
  institutionInCanton := true
  office := .rector
  mandateRunning := true
  convicted := true
  judgmentFinal := true
  offenceUnderFederationLaw := true
  sanction := .fine

/-- Wherever both norms govern, they collide: for each of the three offices and each excluded sanction. -/
theorem collide_of_applies {s : Situation} (ha : mandateEnds.applies s) (hb : noConsequence.applies s) :
    Collide mandateEnds noConsequence s :=
  ⟨ha, hb, fun _ h => h.2 h.1⟩

/-- A rector in Zeničko-dobojski kanton is fined by a final judgment for an offence under the Federation's criminal law.
Čl. 62 st. 1 tač. e ends the mandate that day, since it asks only for a final conviction; KZ čl. 117 st. 2 says that no such
consequence can follow a fine. The laws are of different legal orders and neither yields, so no rule reconciles them. -/
theorem conflict : GenuineConflict mandateEnds noConsequence :=
  ⟨witness,
    collide_of_applies
      (Norm.applies_of_no_exceptions rfl ⟨rfl, .inl rfl, rfl, rfl, rfl⟩)
      (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, trivial⟩),
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- Control: after a prison sentence that is not suspended nothing collides. -/
theorem no_collision_after_prison {s : Situation} (h : s.sanction = .prison ∨ s.sanction = .longTermPrison) :
    ¬ Collide mandateEnds noConsequence s := by
  intro hc
  have hs := hc.2.1.1.2.2.2
  rcases h with h | h <;> rw [h] at hs <;> exact hs

end BihLaw.Findings.Bih2655CrossCheck
