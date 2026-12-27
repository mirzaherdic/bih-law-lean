import BihLaw.Defeasible

/-!
# BIH-3542: second, independent formalization (MH-2550)

Čl. 409 st. 2 punishes whoever puts a computer virus into another's computer and so causes damage; čl. 407 st. 2 whoever without authority
destroys data where the damage exceeds 10.000 KM. The code does not define 'računarski virus' (čl. 123). The same act, the same computer and
the same damage, in two articles of one chapter: read as one offence, sentenced within one range (čl. 52 st. 1).

Entering a virus is not taken to be always a deletion, change or damage of data: čl. 408 lists 'unese' beside 'izmijeni' and 'ošteti', and a
virus can cause damage by filling a network or copying data. So čl. 409 st. 2 is not a special case of čl. 407 st. 1.
-/

namespace BihLaw.Findings.Bih3542CrossCheck

open BihLaw

/-- Krivični zakonik Republike Srpske, consolidated text. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := article }

/-- A main sentence (čl. 44 st. 4: only one of the penalties laid down may be the main one): a fine, or prison in months. -/
inductive Penalty where
  | fine
  | prison (months : Nat)
  deriving Repr, DecidableEq

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from three months (čl. 46 st. 1) to `hi` months. -/
def FineOrPrison (hi : Nat) : Penalty → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

/-- 'Kaznom zatvora od … do …', in months. -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- The offender's fault towards the amount of the damage (čl. 32, 33). -/
inductive Fault where
  | none | negligence | intent
  deriving Repr, DecidableEq

/-- One act of one person. -/
structure Situation where
  /-- 'unese računarski virus' -/
  entersVirus : Bool
  /-- 'u tuđi kompjuter ili kompjutersku mrežu' -/
  anothersComputerOrNetwork : Bool
  /-- 'neovlašteno' -/
  unauthorized : Bool
  /-- 'izbriše, izmijeni, ošteti, prikrije ili na drugi način učini neupotrebljivim kompjuterski podatak ili program' -/
  dataMadeUnusable : Bool
  /-- The act itself and some damage are intended (čl. 28 st. 2). -/
  intent : Bool
  /-- The damage caused, in KM. -/
  damage : Nat
  /-- Fault towards the damage over 10.000 KM (čl. 34). -/
  graverFault : Fault
  /-- An intended graver damage has the features of another offence (čl. 34, last clause). -/
  graverIsOtherOffence : Bool
  /-- 'sa namjerom da onemogući ili znatno ometa postupak elektronske obrade …' (čl. 408), which would bring in a third range. -/
  sabotage : Bool
  /-- A continued offence, whose ceiling is half higher (čl. 57 st. 5). -/
  continued : Bool

/-- The ceiling in months, half higher for a continued offence. -/
def ceiling (s : Situation) (m : Nat) : Nat := if s.continued then m + m / 2 else m

/-- Čl. 407 st. 1: 'Ko neovlašteno izbriše, izmijeni, ošteti, prikrije ili na drugi način učini neupotrebljivim kompjuterski podatak ili
program'. -/
def BasicForm (s : Situation) : Prop := s.unauthorized = true ∧ s.dataMadeUnusable = true ∧ s.intent = true

/-- Čl. 409 st. 2: 'Ko unese računarski virus u tuđi kompjuter ili kompjutersku mrežu i time prouzrokuje štetu, kazniće se novčanom kaznom
ili kaznom zatvora do dvije godine.' -/
def virus : Norm Situation Penalty where
  source := kz "čl. 409 st. 2, čl. 52 st. 1"
  scope s := s.entersVirus = true ∧ s.anothersComputerOrNetwork = true ∧ s.intent = true ∧ 0 < s.damage
  deontic := .duty fun s p => FineOrPrison (ceiling s 24) p

/-- Čl. 34: the graver penalty may be imposed 'ako je u odnosu na tu posljedicu učinilac postupao nehatno, a izuzetno i umišljajno ako time
nisu ostvarena obilježja nekog drugog krivičnog djela'. The last clause takes an intended graver damage out. -/
def otherOffence : Exception Situation where
  source := kz "čl. 34"
  holds s := s.graverFault = .intent ∧ s.graverIsOtherOffence = true

/-- Čl. 407 st. 2: 'Ako je djelom iz stava 1. ovog člana prouzrokovana šteta u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom
zatvora od šest mjeseci do tri godine.' Over 50.000 KM st. 3 applies. The graver penalty needs fault towards the amount (čl. 34). -/
def dataDamage : Norm Situation Penalty where
  source := kz "čl. 407 st. 2 i 1, čl. 34, čl. 52 st. 1"
  scope s := BasicForm s ∧ 10000 < s.damage ∧ s.damage ≤ 50000 ∧ s.graverFault ≠ .none
  exceptions := [otherOffence]
  deontic := .permission fun s p => Prison 6 (ceiling s 36) p

/-- Someone puts a virus into a firm's computer to delete its files. The data were worth 20.000 KM, which he carelessly did not think of. He
does not aim at stopping the processing of data. -/
def witness : Situation :=
  { entersVirus := true, anothersComputerOrNetwork := true, unauthorized := true, dataMadeUnusable := true, intent := true
    damage := 20000, graverFault := .negligence, graverIsOtherOffence := false, sabotage := false, continued := false }

/-- Only čl. 409: the virus fills the network, and the firm loses 500 KM of work; no data are touched. -/
def networkSlowed : Situation := { witness with dataMadeUnusable := false, damage := 500 }

/-- Only čl. 407: the files are deleted by hand. -/
def deletedByHand : Situation := { witness with entersVirus := false }

/-- The conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled dataDamage virus ∧ ¬ Settled virus dataDamage :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := deletedByHand)
      (by simp [dataDamage, BasicForm, deletedByHand, witness]) (by simp [virus, deletedByHand, witness]))
    (not_moreSpecific_of (t := networkSlowed)
      (by simp [virus, networkSlowed, witness]) (by simp [dataDamage, BasicForm, networkSlowed, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- `witness` meets both articles. Two and a half years of prison lie in the range of čl. 407 st. 2 and above that of čl. 409 st. 2; no
mitigation lifts a ceiling. -/
theorem conflict : GenuineConflict dataDamage virus := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, Norm.applies_of_no_exceptions rfl ?_, .prison 30, ?_, ?_⟩, unsettled⟩
  · simp [dataDamage, BasicForm, witness]
  · simp [dataDamage, otherOffence, witness]
  · simp [virus, witness]
  · simp [ceiling, witness, Prison]
  · simp [ceiling, witness, FineOrPrison]

/-- Čl. 409 st. 2 is not a special case of the basic form čl. 407 st. 1 either, so it does not displace the article whose st. 2 grades 'djelo
iz stava 1'. -/
theorem not_special_to_basic_form : ∃ s, virus.scope s ∧ ¬ BasicForm s :=
  ⟨networkSlowed, by simp [virus, networkSlowed, witness], by simp [BasicForm, networkSlowed, witness]⟩

/-- The reading not taken: every virus changes or damages data, so čl. 409 st. 2 is a special case of čl. 407 st. 1 and takes it out of the
article, its graver paragraph included. -/
def dataDamageIfVirusSpecial : Norm Situation Penalty :=
  { dataDamage with exceptions := [otherOffence, { source := kz "čl. 409 st. 2", holds := virus.scope }] }

/-- Control: on that reading nothing collides. -/
theorem no_conflict_if_virus_special : ¬ GenuineConflict dataDamageIfVirusSpecial virus := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact ha.2 { source := kz "čl. 409 st. 2", holds := virus.scope } (by simp [dataDamageIfVirusSpecial]) hb.1

/-- Control: were the act two offences (čl. 56 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 6 36 a ∧ FineOrPrison 24 b :=
  ⟨.prison 30, .prison 24, by simp [Prison], by simp [FineOrPrison]⟩

end BihLaw.Findings.Bih3542CrossCheck
