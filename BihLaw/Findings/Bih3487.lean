import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3487: an official who tortures a suspect to obtain a statement: one to ten years (čl. 149 st. 3 with st. 2) vs one to eight years (čl. 328 st. 2)

Krivični zakonik Republike Srpske (64/17 with every amendment to 78/26 applied in `corpus/`; no official consolidated text). Formalized in MH-2465.

The law: 'Ko primjenom sile, prijetnje ili na drugi nedozvoljen način drugome nanese veliku bol ili teške patnje sa ciljem da od njega ili nekog drugog lica dobije priznanje, iskaz ili
obavještenje, ili da se on ili neko drugo lice zastraši ili nezakonito kazni ili to učini iz bilo kojeg drugog razloga zasnovanog na bilo kom obliku diskriminacije, …' (čl. 149 st. 2); an
official in service: 'za djelo iz stava 2. ovog člana kazniće se kaznom zatvora od jedne do deset godina' (st. 3).
'Službeno lice koje u vršenju službe upotrijebi silu, prijetnju ili drugo nedopušteno sredstvo ili nedopušten način u namjeri da iznudi iskaz ili neku drugu izjavu od osumnjičenog,
odnosno optuženog, svjedoka, vještaka ili drugog lica, …' (čl. 328 st. 1); 'Ako je iznuđivanje iskaza ili izjave praćeno teškim nasiljem ili ako su usljed iznuđenog iskaza nastupile naročito
teške posljedice za osumnjičenog, odnosno optuženog u krivičnom postupku, učinilac će se kazniti kaznom zatvora od jedne do osam godina.' (st. 2).

Modelling choices.
* An official in the exercise of service stands in both articles, so it is in the situation type.
* **Open terms.** 'Velika bol ili teške patnje', 'teško nasilje' and 'naročito teške posljedice' are for the court to find. The theorem says for which cases they are supposed.
* **Specialty.** The conditions cross. Čl. 149 also covers pain inflicted to punish, intimidate or discriminate; čl. 328 st. 2 a statement got by a trick, without pain, with very grave
  consequences. Compared limb by limb, the limb on severe violence alone still reaches violence that hurts nobody (the suspect's home is wrecked before their eyes) or that stupefies (čl. 123 st. 1
  tač. 19 counts hypnosis and drugs as force): `conflict_by_limb`. If severe violence always caused great pain to someone, that limb would be special and prevail: `settled_if_violence_is_pain`.
* **One offence.** The same official, the same violence, the same victim, and the same aim, a statement, which both articles name. Čl. 328 stands in the chapter on official duty and may protect the
  taking of evidence too; then they are two offences and nothing collides: `no_collision_if_two`. This is the main objection. The chapter alone does not decide it.
* Conduct: the punishment determined for the act. One band is the permission to choose within it, the other the duty to stay within it, as in BIH-0096 (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping bands would not collide.
* Prison is at least three months (čl. 46 st. 1). Mitigation (čl. 53, 54) lowers floors and never lifts a ceiling: the witness sentence is above one.
* Priority: one act, so posterior orders nothing; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3487

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum of three months (čl. 46 st. 1) to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

/-- An official, in the exercise of their service, uses force, threat or another impermissible means or way. -/
structure Case where
  /-- Violence is used. -/
  violence : Bool
  /-- Someone is made to feel pain or suffering (čl. 149 st. 2: 'drugome nanese'). -/
  hurtsSomeone : Bool
  /-- The aim is to get a confession, statement or information (both articles). -/
  aimStatement : Bool
  /-- The aim is to intimidate or unlawfully punish, or the reason is discrimination (čl. 149 st. 2). -/
  otherAim : Bool
  /-- A statement was extorted and used against a suspect or accused in criminal proceedings (čl. 328 st. 2, second limb). -/
  statementAgainstAccused : Bool

/-- The pain or suffering is great. -/
def greatPain : OpenTerm Case :=
  { term := "veliku bol ili teške patnje", source := kzSource "čl. 149 st. 2", decidedBy := "the criminal court",
    why := "the code sets no measure of pain or suffering" }

/-- The violence is severe. -/
def severeViolence : OpenTerm Case :=
  { term := "teškim nasiljem", source := kzSource "čl. 328 st. 2", decidedBy := "the criminal court",
    why := "the code does not say when violence is severe" }

/-- The consequences for the suspect or accused are particularly grave. -/
def graveConsequences : OpenTerm Case :=
  { term := "naročito teške posljedice", source := kzSource "čl. 328 st. 2", decidedBy := "the criminal court",
    why := "the code does not say which consequences are particularly grave" }

/-- Čl. 149 st. 3 with st. 2, quoted above. Conditions encoded: great pain or suffering inflicted, with one of the aims. The court may impose one to ten years. -/
def torture149 : Norm Case Punishment :=
  { source := kzSource "čl. 149 st. 2, 3"
    scope := fun s => (s.hurtsSomeone = true ∧ greatPain.Holds s) ∧ (s.aimStatement = true ∨ s.otherAim = true)
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- The first limb of čl. 328 st. 2: extortion of a statement accompanied by severe violence. -/
def ViolentExtortion (s : Case) : Prop := s.aimStatement = true ∧ s.violence = true ∧ severeViolence.Holds s

/-- Čl. 328 st. 2 with st. 1, quoted above. Conditions encoded: the intent to extort a statement, with severe violence or particularly grave consequences. The court must stay within one to eight
years. -/
def extortion328 : Norm Case Punishment :=
  { source := kzSource "čl. 328 st. 1, 2"
    scope := fun s => ViolentExtortion s ∨ (s.aimStatement = true ∧ s.statementAgainstAccused = true ∧ graveConsequences.Holds s)
    deontic := .duty fun _ p => prisonFromTo 12 96 p }

/-- Witness: a police officer beats a suspect severely, causing great pain, to get a confession. -/
def witness : Case :=
  { violence := true, hurtsSomeone := true, aimStatement := true, otherAim := false, statementAgainstAccused := false }

/-- A prison guard beats a prisoner as a punishment, asking nothing: čl. 149 only. -/
def punishment : Case := { witness with aimStatement := false, otherAim := true }

/-- An official gets a false confession by a trick, without pain, and the accused is convicted on it: čl. 328 st. 2 only. -/
def trick : Case := { witness with violence := false, hurtsSomeone := false, statementAgainstAccused := true }

/-- Officers wreck the suspect's home before their eyes and hurt nobody: čl. 328 st. 2, first limb, only. -/
def wreckedHome : Case := { witness with hurtsSomeone := false }

theorem torture_not_special (hp : greatPain.Holds punishment) : ¬ MoreSpecific torture149 extortion328 :=
  not_moreSpecific_of (t := punishment) ⟨⟨rfl, hp⟩, Or.inr rfl⟩
    (fun h => h.elim (fun g => Bool.noConfusion g.1) (fun g => Bool.noConfusion g.1))

/-- The witness in words: a police officer beats a suspect to get a confession; the court finds the pain great and the violence severe. That is torture by an official, for which čl. 149 st. 3
allows nine years, and extortion of a statement with severe violence, for which čl. 328 st. 2 allows at most eight. The other two hypotheses only say that each article has a case of its own: some
beating as a punishment causes great pain, and some conviction on a confession got by a trick is a particularly grave consequence. -/
theorem conflict (hw : Determined [greatPain, severeViolence] witness) (hp : Determined [greatPain] punishment)
    (ht : Determined [graveConsequences] trick) : GenuineConflict torture149 extortion328 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, hw _ (by simp)⟩, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl (Or.inl ⟨rfl, rfl, hw _ (by simp)⟩),
      .prison 108, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl (torture_not_special (hp _ (by simp)))
      (not_moreSpecific_of (t := trick) (Or.inr ⟨rfl, rfl, ht _ (by simp)⟩) (fun h => Bool.noConfusion h.1.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Čl. 328 st. 2 compared limb by limb -/

/-- The limb on severe violence as a rule of its own. -/
def violenceLimb : Norm Case Punishment := { extortion328 with scope := ViolentExtortion }

/-- The conflict stays, if violence that hurts nobody can be severe. -/
theorem conflict_by_limb (hw : Determined [greatPain, severeViolence] witness) (hp : Determined [greatPain] punishment)
    (hv : Determined [severeViolence] wreckedHome) : GenuineConflict torture149 violenceLimb :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, hw _ (by simp)⟩, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hw _ (by simp)⟩,
      .prison 108, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := punishment) ⟨⟨rfl, hp _ (by simp)⟩, Or.inr rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := wreckedHome) ⟨rfl, rfl, hv _ (by simp)⟩ (fun h => Bool.noConfusion h.1.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Officers keep a suspect awake for days until they talk: suffering without violence. Čl. 149 only. -/
def sleepless : Case := { witness with violence := false }

/-- Čl. 149 st. 2 confined to its first aim, a confession, statement or information. -/
def statementTorture : Norm Case Punishment :=
  { torture149 with scope := fun s => (s.hurtsSomeone = true ∧ greatPain.Holds s) ∧ s.aimStatement = true }

/-- Added in the cross-check (MH-2547): the conflict stays also when both articles are cut down to the alternative the witness
meets, since great suffering can be caused without violence and severe violence can hurt nobody. -/
theorem conflict_by_limb_both_sides (hw : Determined [greatPain, severeViolence] witness)
    (hp : Determined [greatPain] sleepless) (hv : Determined [severeViolence] wreckedHome) :
    GenuineConflict statementTorture violenceLimb :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, hw _ (by simp)⟩, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hw _ (by simp)⟩,
      .prison 108, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := sleepless) ⟨⟨rfl, hp _ (by simp)⟩, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := wreckedHome) ⟨rfl, rfl, hv _ (by simp)⟩ (fun h => Bool.noConfusion h.1.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Not taken: if all severe violence caused someone great pain, that limb would be special to čl. 149 and its lower ceiling would prevail. -/
theorem settled_if_violence_is_pain (hall : ∀ s, severeViolence.Holds s → s.hurtsSomeone = true ∧ greatPain.Holds s)
    (hp : greatPain.Holds punishment) : Settled violenceLimb torture149 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s h => ⟨hall s h.2.2, Or.inl h.1⟩, punishment, ⟨⟨rfl, hp⟩, Or.inr rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true torture149) (ifTwo false extortion328) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3487
