import BihLaw.Defeasible

/-!
# BIH-2099: procedure for a dispute between parents on exercising parental care (FBiH Porodični zakon) — rejected

Text: Porodični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 35/05 with 31/14 and the judgment U-22/16 (32/19)
applied in the corpus; the correction 41/05 was not read.

* čl. 141 st. 3: "U slučaju spora između roditelja o ostvarivanju roditeljskog staranja, odluku donosi sud u vanparničnom postupku na prijedlog
  roditelja, djeteta koje je sposobno shvatiti značenje i pravne posljedice svojih radnji, ili organa starateljstva na čijem području dijete ima
  prebivalište." With čl. 319 st. 1: "U vanparničnom postupku odluke se donose u obliku rješenja."
* čl. 272 st. 2: "Sporovi iz odnosa roditelja i djece su: sporovi o utvrđivanju ili osporavanju materinstva ili očinstva, te sporovi o tome sa kojim
  će roditeljem dijete živjeti, o načinu održavanja osobnih odnosa i neposrednih kontakata djeteta sa drugim roditeljem i o roditeljskom staranju i
  sporovi o izdržavanju djeteta, …" With čl. 273 st. 3: "Prvostepeni sud dužan je donijeti presudu …"

**Why there is no conflict.** Čl. 141 st. 3 is the special rule. Every dispute between parents on exercising the care is a dispute on parental care;
čl. 272 st. 2 also covers disputes on the care with someone other than a parent (čl. 144 st. 2: another person keeps the child, 'po tužbi'), new
decisions asked for by the guardianship authority (čl. 143, 'po tužbi'), and all its other matters. The conditions of čl. 141 st. 3 are strictly
narrower, both provisions are in one act, and no clause points the other way (`settled`). The law uses the same technique elsewhere: it sends single
questions of the care to non-contentious proceedings by name (čl. 142 st. 4, 148, 153 st. 1, 154 st. 1, 155 st. 3), and čl. 268 st. 1 announces
both kinds of proceedings for relations of parents and children. The disputes of parents who live apart, on who the child lives with and on the
other parent's part in the care, stay contentious (čl. 142 st. 2, 304 st. 1).

**What it rests on.** Were čl. 272 st. 2 to speak, by 'o roditeljskom staranju', of exactly the disputes of čl. 141 st. 3, nothing would order the
two (`conflict_if_same_cases`). Its words are wider.
-/

namespace BihLaw.Findings.Bih2099

open BihLaw

def pz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- What the dispute is about. -/
inductive Predmet where
  /-- "o ostvarivanju roditeljskog staranja": how the care is exercised -/
  | ostvarivanjeStaranja
  /-- another question of parental care (who has it, a new decision on it) -/
  | drugoOStaranju
  /-- "sa kojim će roditeljem dijete živjeti" -/
  | saKimZivi
  /-- "o načinu održavanja osobnih odnosa i neposrednih kontakata" -/
  | kontakti
  | materinstvoOcinstvo
  | izdrzavanjeDjeteta
  /-- outside čl. 272 st. 2 -/
  | ostalo
  deriving DecidableEq

/-- Who asks the court. -/
inductive Pokretac where
  | roditelj
  | dijete
  | organStarateljstva
  | drugi
  deriving DecidableEq

structure Dijete where
  ime : String

/-- A case on which a court of first instance has to decide. -/
structure Predmeti where
  predmet : Predmet
  /-- the dispute is "između roditelja" -/
  izmedjuRoditelja : Bool
  pokretac : Pokretac
  dijete : Dijete

inductive Postupak where
  | vanparnicni
  | parnicni
  deriving DecidableEq

inductive Oblik where
  | rjesenje
  | presuda
  deriving DecidableEq

structure Odluka where
  postupak : Postupak
  oblik : Oblik

def sposobno : OpenTerm Dijete :=
  { term := "djeteta koje je sposobno shvatiti značenje i pravne posljedice svojih radnji"
    source := pz "čl. 141 st. 3"
    decidedBy := "the court conducting the proceedings"
    why := "the law gives no criteria for the child's understanding" }

/-- čl. 141 st. 3 with 319 st. 1: the parents dispute the exercise of the care, and one of those it names asks the court. -/
def cl141 : Norm Predmeti Odluka :=
  { source := pz "čl. 141 st. 3"
    scope := fun s => s.predmet = .ostvarivanjeStaranja ∧ s.izmedjuRoditelja = true ∧
      (s.pokretac = .roditelj ∨ (s.pokretac = .dijete ∧ sposobno.Holds s.dijete) ∨ s.pokretac = .organStarateljstva)
    deontic := .duty fun _ o => o.postupak = .vanparnicni ∧ o.oblik = .rjesenje }

/-- čl. 272 st. 2 with 273 st. 3: every matter the paragraph lists, whoever the parties are. -/
def cl272 : Norm Predmeti Odluka :=
  { source := pz "čl. 273 st. 3"
    scope := fun s => s.predmet ≠ .ostalo
    deontic := .duty fun _ o => o.postupak = .parnicni ∧ o.oblik = .presuda }

theorem collide (d : Dijete) : Collide cl141 cl272 ⟨.ostvarivanjeStaranja, true, .roditelj, d⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => Predmet.noConfusion h),
    fun _ h => Postupak.noConfusion (h.1.1.symm.trans h.2.1)⟩

/-- Strictly narrower: the counterexample is a dispute with a third person who keeps the child (čl. 144 st. 2). -/
theorem settled : Settled cl141 cl272 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h k => Predmet.noConfusion (h.1.symm.trans k),
      ⟨.drugoOStaranju, false, .roditelj, ⟨""⟩⟩, (fun h => Predmet.noConfusion h), fun h => Predmet.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-2099 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict cl141 cl272 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- čl. 272 st. 2 read as naming only the cases of čl. 141 st. 3. -/
def cl272Same : Norm Predmeti Odluka := { cl272 with scope := cl141.scope }

/-- On that reading, which the words do not support, nothing would order the two. -/
theorem conflict_if_same_cases (d : Dijete) : GenuineConflict cl141 cl272Same :=
  ⟨⟨.ostvarivanjeStaranja, true, .roditelj, d⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
      fun _ h => Postupak.noConfusion (h.1.1.symm.trans h.2.1)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2099
