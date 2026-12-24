import BihLaw.Defeasible

/-!
# BIH-2165 (rejected): conditional release from juvenile imprisonment, not before one year (FBiH Krivični zakon čl. 113 st. 5) vs not before six months (FBiH Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku čl. 53 st. 1)

"The code": Krivični zakon Federacije Bosne i Hercegovine, 36/03 to 58/25. "The special law": Službene novine Federacije BiH 7/14, 74/20.
Formalized in MH-1301.

* Code čl. 113 st. 5: "Osuđeni maloljetnik može biti uvjetno otpušten s izdržavanja kazne ako je izdržao trećinu kazne, ali ne prije nego što je
  proveo jednu godinu u krivično-popravnoj ustanovi. …"
* Special law čl. 53 st. 1: conditional release after a third of the sentence, "ali ne prije nego što je isteklo šest mjeseci u
  kazneno-popravnoj ustanovi".

**The collision.** After eight months of a sentence of two years the special law lets the court release the juvenile and the code does not
(`collide`).

**Why it is no defect.** The legal order says which rule applies (`settled`), on two bases:
* *express*: code čl. 14 st. 2: "Odredbe općeg dijela ovog zakona primjenjuju se prema djeci starijoj od 14 godina i mlađim punoljetnim osobama,
  osim ako posebnim zakonom nije drukčije propisano." Čl. 113 stands in the general part. Special law čl. 11 says the same from its side: the
  code and other general rules apply "ako ovim zakonom nije drugačije propisano";
* *posterior*: 58/25 čl. 22 replaced only st. 1 of čl. 113, so the year of st. 5 is that of 36/03, in force on 1 August 2003 (čl. 421); the
  special law entered into force on 6 February 2014.

No basis points to the code: the two norms have the same conditions, so neither is more special, and the special law gives way to nothing.

Modelling choices.
* Both norms speak of a person serving juvenile imprisonment; the third of the sentence, which both ask for, is part of what they allow.
* Should 58/25 be taken to have enacted the whole of čl. 113 anew, posterior would point to the code and the pair would not be settled
  (`unsettled_if_reenacted`). Its čl. 22 does not do so.
-/

namespace BihLaw.Findings.Bih2165

open BihLaw

/-- A convicted person. -/
structure Prisoner where
  /-- serves juvenile imprisonment -/
  juvenilePrison : Bool
  /-- the sentence, in months -/
  sentence : Nat
  /-- served so far, in months -/
  served : Nat
  deriving Repr

/-- What the court decides on conditional release. -/
inductive Decision where
  | release
  | refuse
  deriving DecidableEq, Repr

def specialAct : String := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"

/-- Special law čl. 53 st. 1 (quoted above). Conditions encoded: juvenile imprisonment. Allowed: release after a third of the sentence and at
least six months. -/
def sixMonths : Norm Prisoner Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := specialAct,
                gazette := "Službene novine Federacije BiH 7/14, 74/20", article := "čl. 53 st. 1" }
    enacted := 20140206
    scope := fun p => p.juvenilePrison = true
    deontic := .permission fun p d => d = .release → p.sentence ≤ 3 * p.served ∧ 6 ≤ p.served }

/-- Code čl. 113 st. 5 (quoted above). Conditions encoded: juvenile imprisonment. Compliant: no release before a third of the sentence and one
year. Gives way to the special law (čl. 14 st. 2). -/
def oneYear : Norm Prisoner Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
                article := "čl. 113 st. 5" }
    enacted := 20030801
    scope := fun p => p.juvenilePrison = true
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act = specialAct
    deontic := .duty fun p d => d = .release → p.sentence ≤ 3 * p.served ∧ 12 ≤ p.served }

/-- Eight months served of a sentence of two years. -/
def witness : Prisoner := { juvenilePrison := true, sentence := 24, served := 8 }

/-- The two rules do collide: the special law allows the release, the code forbids it. -/
theorem collide : Collide sixMonths oneYear witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    .release, fun _ => ⟨by decide, by decide⟩, fun h => absurd (h rfl).2 (by decide)⟩

/-- By the code's own clause the special law is the one to apply. -/
theorem by_clause : PrevailsBy .express sixMonths oneYear :=
  Or.inl ⟨rfl, rfl, rfl⟩

/-- It is also the later one. -/
theorem by_time : PrevailsBy .posterior sixMonths oneYear :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- No rule points to the code. -/
theorem none_for_code : ∀ β, ¬ PrevailsBy β oneYear sixMonths
  | .specialis, ⟨_, _, _, _, ht, hn⟩ => hn ht
  | .posterior, ⟨_, _, _, _, h⟩ => absurd h (by decide)
  | .superior, ⟨h, _⟩ => by
      rcases h with ⟨_, h⟩ | h | h
      · exact Nat.lt_irrefl _ h
      · exact Jurisdiction.noConfusion h.1
      · exact h
  | .express, h => by
      rcases h with h | h
      · exact h
      · exact h.1

theorem settled : Settled sixMonths oneYear :=
  ⟨⟨.express, rfl, by_clause⟩, none_for_code⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict sixMonths oneYear :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

theorem act_ne : oneYear.source.act ≠ sixMonths.source.act := by decide

/-- The dates matter: had 58/25 (2025) enacted st. 5 anew, the later act would be the code, the bases would point both ways, and the special law
would not be settled over it by `Settled`. -/
theorem unsettled_if_reenacted (d : Nat) (h : 20140206 < d) : ¬ Settled sixMonths { oneYear with enacted := d } :=
  fun hs => hs.2 .posterior ⟨rfl, rfl, act_ne, by decide, h⟩

end BihLaw.Findings.Bih2165
