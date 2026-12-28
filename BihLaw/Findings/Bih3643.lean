import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3643: an official who refuses someone the use of their language because of their nationality: a fine or up to one year (Brčko Krivični zakon čl. 174 st. 3) vs one to eight years (čl. 174 st. 2)

The Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2645.

Modelling choices.
* The use of one's language and script before the District's bodies is a right laid down by law, as st. 1 asks: Statut Brčko distrikta čl. 6
  st. 1 ('Bosanski, hrvatski i srpski jezik, te latinično i ćirilično pismo su u ravnopravnoj upotrebi za sve službene svrhe.'), Zakon o
  upravnom postupku čl. 16 st. 1 ('… se ravnopravno koriste u upravnom postupku'). So its denial on a ground of st. 1 is an offence of st. 1.
* St. 3 names no ground: an official who returns a Cyrillic submission because they cannot read it falls under it. St. 2 covers every other
  right, unjustified privileges, and a responsible person of a company. The conditions cross.
* The weak point. If every refusal of a language is by itself made 'na osnovu razlike u … jeziku', st. 3 still reaches the refusal of a script
  for another reason, for a script is not among the differences of st. 1 (`conflict_if_refusal_is_distinction`). Only if the refusal of a
  script counts too is st. 3 the narrower rule, which then prevails (`settled_if_every_refusal_is_distinction`). St. 1 asks for the reason of
  the denial, a difference between persons, not for its object.
* Not taken: that st. 3 takes all refusals of a language out of st. 2, whatever the reason (`no_collision_if_displaced`). The act does not say
  so, and an official would then risk less (one year) than anyone else under st. 1 (six months to five years).
* One offence described twice: the same official, the same refusal, the same right of the same citizen, in one article. The reading of two
  offences is `no_collision_if_two`.
* A range is read as a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učiniocu krivičnog
  djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not
  collide. 'Do …' starts at 30 days (čl. 43 st. 1), written as one month.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence of `conflict` is above a ceiling.
* Priority: one act, so *posterior* does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3643

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- Conduct: the punishment the court fixes for the one act; prison in months (čl. 43 st. 2). -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- Who acts (čl. 2 st. 3, 5, 6). -/
inductive Role where
  /-- an official or responsible person in an institution of the District (st. 3), so also one 'u Brčko distriktu' (st. 2) -/
  | inInstitution
  /-- a responsible person of a company in the District: st. 2 only -/
  | inCompany
  | anyoneElse
  deriving DecidableEq, Repr

/-- Why the person is treated so. -/
inductive Ground where
  | nationality
  | language
  /-- another difference of st. 1: race, colour, religion, belief, sex, orientation, education, social position or origin -/
  | otherListed
  /-- 'kojem drugom položaju', enough for a privilege only -/
  | otherStatus
  /-- no difference between persons: the official cannot read the script, has no form in it -/
  | none
  deriving DecidableEq, Repr

/-- What is denied or limited. -/
inductive Denied where
  | languageUse
  | scriptUse
  /-- another civil right laid down as st. 1 says -/
  | otherRight
  | nothing
  deriving DecidableEq, Repr

/-- One intended act of a person towards a citizen. -/
structure Case where
  role : Role
  ground : Ground
  denied : Denied
  /-- 'neopravdane povlastice ili pogodnosti' (st. 1) -/
  privilege : Bool
  /-- The citizen is exercising rights or addressing a body, institution, company or other legal person, and the refusal is contrary to the
  rules on the equal use of languages and scripts (st. 3; for st. 1 that the use is a right laid down). -/
  protectedUse : Bool

/-- Readings of 'na osnovu razlike u … jeziku' for a refused language or script. -/
inductive Reading where
  /-- the reason of the refusal must be a listed difference (taken) -/
  | reason
  /-- every refusal of a language is a distinction by language -/
  | languageIsDistinction
  /-- every refusal of a language or a script is -/
  | scriptToo
  deriving DecidableEq, Repr

/-- The act is done on a difference listed in st. 1. -/
def listed (r : Reading) (s : Case) : Prop :=
  s.ground = .nationality ∨ s.ground = .language ∨ s.ground = .otherListed ∨
    (r ≠ .reason ∧ s.denied = .languageUse) ∨ (r = .scriptToo ∧ s.denied = .scriptUse)

/-- A right of st. 1 is denied. -/
def deniesRight (s : Case) : Prop :=
  s.denied = .otherRight ∨ ((s.denied = .languageUse ∨ s.denied = .scriptUse) ∧ s.protectedUse = true)

/-- Čl. 174 st. 2 with st. 1: "Ko na osnovu razlike u rasi, boji kože, nacionalnoj ili etničkoj pripadnosti, vjeri, … jeziku, … uskrati ili
ograniči građanska prava utvrđena Ustavom BiH, … Statutom, zakonom, … ili ko na osnovu takve razlike ili pripadnosti ili kojem drugom
položaju daje građanima neopravdane povlastice ili pogodnosti …" and "Službeno ili odgovorno lice u Brčko distriktu koje učini krivično djelo
iz stava 1 ovoga člana, kaznit će se kaznom zatvora od jedne do osam godina." The court may impose any sentence of the range. -/
def discrimination (r : Reading) : Norm Case Punishment :=
  { source := kzSource "čl. 174 st. 1, st. 2"
    scope := fun s => s.role ≠ .anyoneElse ∧
      ((listed r s ∧ deniesRight s) ∨ ((listed r s ∨ s.ground = .otherStatus) ∧ s.privilege = true))
    deontic := .permission fun _ c => match c with
      | .fine => False
      | .prison m => 12 ≤ m ∧ m ≤ 96 }

/-- Čl. 174 st. 3: "Službeno ili odgovorno lice u institucijama Brčko distrikta koje suprotno propisima o ravnopravnoj upotrijebi jezika i
pisama … uskrati ili ograniči građaninu da pri ostvarivanju svojih prava ili pri obraćanju tijelima vlasti i institucijama u Brčko distriktu,
trgovačkim društvima i drugim pravnim licima upotrijebe svoj jezik ili pismo, kaznit će se novčanom kaznom ili kaznom zatvora do jedne
godine." No ground is asked for. The court must stay within the range. -/
def languageRefusal : Norm Case Punishment :=
  { source := kzSource "čl. 174 st. 3"
    scope := fun s => s.role = .inInstitution ∧ s.protectedUse = true ∧ (s.denied = .languageUse ∨ s.denied = .scriptUse)
    deontic := .duty fun _ c => match c with
      | .fine => True
      | .prison m => 1 ≤ m ∧ m ≤ 12 }

/-- Čl. 174 st. 2 as a duty. -/
def mustDiscrimination : Norm Case Punishment :=
  { discrimination .reason with deontic := .duty fun _ c => match c with
      | .fine => False
      | .prison m => 12 ≤ m ∧ m ≤ 96 }

/-- Čl. 174 st. 3 as a permission. -/
def mayLanguage : Norm Case Punishment :=
  { languageRefusal with deontic := .permission fun _ c => match c with
      | .fine => True
      | .prison m => 1 ≤ m ∧ m ≤ 12 }

/-- Witness: an official returns a citizen's submission written in the citizen's language, because of the citizen's nationality. -/
def witness : Case :=
  { role := .inInstitution, ground := .nationality, denied := .languageUse, privilege := false, protectedUse := true }

/-- The official returns a submission because they cannot read its script: st. 3 only. -/
def cannotRead : Case := { witness with ground := .none, denied := .scriptUse }

/-- The official refuses a permit because of the citizen's nationality: st. 2 only. -/
def otherRight : Case := { witness with denied := .otherRight }

/-- The witness in words: an official returns a submission because of the nationality of the citizen who wrote it in their own language. That is
a discriminatory denial of a right, for which st. 2 lets the court impose three years, and a refusal of the use of a language, for which st. 3
forbids more than one. -/
theorem conflict : GenuineConflict (discrimination .reason) languageRefusal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]),
      Norm.applies_of_no_exceptions rfl (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]),
      .prison 36, by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight], by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherRight) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]))
      (not_moreSpecific_of (t := cannotRead) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same when every refusal of a language counts as a distinction by language. -/
theorem conflict_if_refusal_is_distinction : GenuineConflict (discrimination .languageIsDistinction) languageRefusal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]),
      Norm.applies_of_no_exceptions rfl (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]),
      .prison 36, by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight], by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherRight) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]))
      (not_moreSpecific_of (t := cannotRead) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other direction: st. 3 allows a fine, st. 2 only prison. Supposes no mitigating circumstances. -/
theorem conflict_reverse : GenuineConflict mayLanguage mustDiscrimination :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]),
      Norm.applies_of_no_exceptions rfl (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]),
      .fine, by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight], by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := cannotRead) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]))
      (not_moreSpecific_of (t := otherRight) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]) (by simp [discrimination, languageRefusal, mustDiscrimination, mayLanguage, listed, deniesRight, witness, cannotRead, otherRight]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Not taken: were every refusal of a language or a script a distinction by language, st. 3 would be the narrower rule and prevail. -/
theorem settled_if_every_refusal_is_distinction : Settled languageRefusal (discrimination .scriptToo) := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, otherRight, ?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro s ⟨hr, hp, hd⟩
    refine ⟨by simp [hr], Or.inl ⟨?_, Or.inr ⟨hd, hp⟩⟩⟩
    rcases hd with hd | hd <;> simp [listed, hd]
  · simp [discrimination, listed, deniesRight, otherRight, witness]
  · simp [languageRefusal, otherRight, witness]

/-- St. 2 with an exception for every refusal of a language that the text does not state. -/
def discriminationIfDisplaced : Norm Case Punishment :=
  { discrimination .reason with exceptions := [{ source := kzSource "čl. 174 st. 3", holds := languageRefusal.scope }] }

/-- Not taken: with such an exception nothing would collide. -/
theorem no_collision_if_displaced (s : Case) : ¬ GenuineConflictAt discriminationIfDisplaced languageRefusal s := by
  intro hg
  exact not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, hg.1.2.1.1⟩) hg

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true (discrimination .reason)) (ifTwo false languageRefusal) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3643
