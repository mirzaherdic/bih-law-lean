import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2963: shouting from the balcony of a flat: exactly 100 KM (HNK čl. 5 st. 1 tač. a with čl. 3 tač. b) vs 200–500 KM (čl. 5 st. 2 tač. a)

Zakon o javnom redu i miru of Hercegovačko-neretvanski kanton (Službene novine Hercegovačko-neretvanskog kantona 9/09, in `corpus/`). Formalized in MH-2850.

Modelling choices.
* A balcony is read as an outer part of the flat (čl. 3 tač. b) and as part of 'stan' (čl. 5 st. 2 tač. a), and 'vika' and 'galama' as the same loud shouting.
* Čl. 3 tač. b counts it as a public place only when it can be seen from one and order is disturbed by music or shouting, 'u slučajevima posebno
  propisanim ovim Zakonom'. These words are read as the cases in which the law punishes that noise. If they ask for an item that names flats, only
  čl. 5 st. 2 tač. a is left and nothing collides (`no_common_case_if_only_items_on_flats`).
* Order disturbed by noise is read as people upset by it in the public place ('uznemirava građane i remeti javni red i mir', čl. 3 tač. j).
* 'Nepotrebna buka' is sound above the permitted level (čl. 3 tač. k). 'Vika' in čl. 5 st. 1 tač. a asks for no level.
* One misdemeanour or two (FBiH Zakon o prekršajima čl. 2 st. 1, 12, 24; docs/method, 'Two fine ranges for one act'). Both items stand in
  one law of one canton, so čl. 12 st. 3 does not separate them. They punish the same person for the same sound, heard by the same people; the
  place is described twice. Read as one misdemeanour, so both amounts bound the one fine. An inference: `no_collision_if_two`.
* 'Kaznit će se' orders the fine. Čl. 19 lets a fine go below the lowest amount in mitigating circumstances, down to the 30 KM of čl. 22
  st. 4: encoded, and the witness has none. A reprimand or a conditional sentence (čl. 21, 25, 27) is not a fine and is not modelled.
* The person is an adult who acts as a private person: companies, craftsmen and minors have rules of their own.
* Priority. One act, so *posterior* does not order the items, and none has a clause. Compared whole, their conditions cross. Two other
  comparisons are open to a court, and no words decide:
  A. the item on flats as the special rule for the noise it describes (`not_genuine_if_flat_rule_special`). For it: it names the dwelling, and with
     'građana ili stanara' also those outside the building; the definition would keep other uses.
     Against it: this law's sentence on balconies speaks of music and shouting only, so little but houses would be left to it.
  B. the definition's sentence on flats compared alone. Here this changes nothing: shouting below the permitted level that still disturbs order falls
     under st. 1 only, so the conditions still cross (`conflict_if_sentence_on_flats_compared_alone`).
-/

namespace BihLaw.Findings.Bih2963

/-- `outer`: an outer part of a flat in a residential building (balcony, terrace); `inner`: a room in it. -/
inductive Place where
  | street
  | outer
  | inner
  deriving DecidableEq, Repr

/-- What the person does. `insolence`: indecent or insolent behaviour without noise. -/
inductive Act where
  | quarrel
  | shouting
  | insolence
  | banging
  | loudMusic
  deriving DecidableEq, Repr

/-- One act of noise or disorder by one person. -/
structure Case where
  place : Place
  /-- In view of a public place ('dostupna vidiku s javnog mjesta'). -/
  visible : Bool
  act : Act
  /-- Above the permitted level of sound ('preko dopuštene granice intenziteta', čl. 3 tač. k). -/
  aboveLimit : Bool
  /-- People in the public place are upset, so that order is disturbed. -/
  citizensUpset : Bool
  /-- Tenants of the building are upset. -/
  tenantsUpset : Bool
  /-- An adult acting as a private person. -/
  privateAdult : Bool
  /-- Mitigating circumstances and no graver consequences (Zakon o prekršajima čl. 19). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-! Conduct (`Nat`): the fine imposed for the act, in KM. -/

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article }

/-- Čl. 5 st. 1 tač. a: "Novčanom kaznom od 100,00 KM će se kazniti za prekršaj: … ko na javnom mjestu narušava javni red i mir svađom, vikom,
nepristojnim ili drskim ponašanjem". Čl. 3 tač. b: "Vanjski dijelovi kuće i stana u stambenim zgradama izuzetno se smatraju
javnim mjestom, ako su dostupna vidiku s javnog mjesta, jedino pod uvjetom kada se u njima ili iz njih muzikom, galamom i vikom narušava javni red i
mir u slučajevima posebno propisanim ovim Zakonom."

Conditions: a street or another public place, with a quarrel, shouting or indecent behaviour; or an outer part of a flat in view of one, with shouting;
order disturbed. -/
def publicItem : Norm Case Nat :=
  { source := lawSource "čl. 5 st. 1 tač. a, čl. 3 tač. b"
    scope := fun s => s.privateAdult = true ∧ s.citizensUpset = true ∧
      ((s.place = .street ∧ (s.act = .quarrel ∨ s.act = .shouting ∨ s.act = .insolence)) ∨
        (s.place = .outer ∧ s.visible = true ∧ s.act = .shouting))
    deontic := .duty fun s c => c = 100 ∨ (s.mitigated = true ∧ 30 ≤ c ∧ c ≤ 100) }

/-- Čl. 5 st. 2 tač. a: "Novčanom kaznom od 200,00 - 500,00 KM će se kazniti za prekršaj: … ko u stanu stvara ili izaziva nepotrebnu buku galamom,
lupanjem ili puštanjem preglasne muzike uslijed čega dolazi do negodovanja i uznemirenja građana ili stanara u stambenoj zgradi".

Conditions: a flat, its balcony included; noise above the permitted level by shouting, banging or too loud music; citizens or tenants upset. -/
def flatItem : Norm Case Nat :=
  { source := lawSource "čl. 5 st. 2 tač. a"
    scope := fun s => s.privateAdult = true ∧ (s.place = .outer ∨ s.place = .inner) ∧ s.aboveLimit = true ∧
      (s.act = .shouting ∨ s.act = .banging ∨ s.act = .loudMusic) ∧
      (s.citizensUpset = true ∨ s.tenantsUpset = true)
    deontic := .duty fun s c => (200 ≤ c ∧ c ≤ 500) ∨ (s.mitigated = true ∧ 30 ≤ c ∧ c ≤ 500) }

/-- At night someone shouts above the permitted level on a balcony in view of the street and upsets passers-by and neighbours. -/
def witness : Case :=
  { place := .outer, visible := true, act := .shouting, aboveLimit := true, citizensUpset := true, tenantsUpset := true,
    privateAdult := true, mitigated := false }

/-- Someone shouts in the street: under st. 1 only. -/
def inTheStreet : Case :=
  { place := .street, visible := true, act := .shouting, aboveLimit := true, citizensUpset := true, tenantsUpset := false,
    privateAdult := true, mitigated := false }

/-- Someone shouts in a room, and only the tenants are upset: under st. 2 only. -/
def insideOnly : Case :=
  { place := .inner, visible := false, act := .shouting, aboveLimit := true, citizensUpset := false, tenantsUpset := true,
    privateAdult := true, mitigated := false }

theorem collide : Collide publicItem flatItem witness :=
  ⟨⟨by simp [publicItem, witness], by simp [publicItem, witness]⟩, ⟨by simp [flatItem, witness], by simp [flatItem, witness]⟩, by
    intro c ⟨h₁, h₂⟩
    rcases h₁ with h₁ | h₁
    · rcases h₂ with h₂ | h₂
      · omega
      · exact absurd h₂.1 (by decide)
    · exact absurd h₁.1 (by decide)⟩

theorem public_not_narrower : ¬ MoreSpecific publicItem flatItem :=
  not_moreSpecific_of (t := inTheStreet) (by simp [publicItem, flatItem, inTheStreet]) (by simp [publicItem, flatItem, inTheStreet])

theorem flat_not_narrower : ¬ MoreSpecific flatItem publicItem :=
  not_moreSpecific_of (t := insideOnly) (by simp [publicItem, flatItem, insideOnly]) (by simp [publicItem, flatItem, insideOnly])

/-- The witness in words: shouting at night, above the permitted level and without mitigating circumstances, on a balcony in view of the street. By čl. 3
tač. b the balcony is a public place, since the shouting from it disturbs order, and the fine is exactly 100 KM (čl. 5 st. 1 tač. a); it is also part of a
flat, and the fine is at least 200 KM (st. 2 tač. a). Shouting in the street falls under st. 1 only, shouting in a room heard only by tenants under st. 2
only: the conditions cross. -/
theorem conflict : GenuineConflict publicItem flatItem :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl public_not_narrower flat_not_narrower
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings the words leave open -/

/-- `publicItem` if the item on flats is the special rule for the noise it describes: an exception of the item on public
places. No clause says so ('osim ako', 'izuzetno' are missing). -/
def publicItemIfFlatRuleSpecial : Norm Case Nat :=
  { publicItem with exceptions := { source := flatItem.source, holds := flatItem.scope } :: publicItem.exceptions }

/-- Reading A. If the item on flats takes all the noise it describes, nothing collides. -/
theorem not_genuine_if_flat_rule_special : ¬ GenuineConflict publicItemIfFlatRuleSpecial flatItem := by
  intro ⟨_, h⟩
  exact h.1.1.2 _ (List.mem_cons_self ..) h.1.2.1.1

/-- `publicItem` on the definition's sentence about outer parts of flats alone. -/
def publicItemOnFlats : Norm Case Nat :=
  { publicItem with scope := fun s => publicItem.scope s ∧ s.place = .outer }

/-- Shouting on a balcony below the permitted level that still disturbs order: under st. 1 only. -/
def belowTheLimit : Case := { witness with aboveLimit := false }

/-- Reading B. Also when only the sentence on flats is compared, the conditions cross and the conflict stays. -/
theorem conflict_if_sentence_on_flats_compared_alone : GenuineConflict publicItemOnFlats flatItem :=
  ⟨witness, ⟨⟨⟨collide.1.1, rfl⟩, collide.1.2⟩, collide.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := belowTheLimit) ⟨by simp [publicItem, belowTheLimit, witness], rfl⟩ (by simp [flatItem, belowTheLimit, witness]))
      (not_moreSpecific_of (t := insideOnly) (by simp [publicItem, flatItem, insideOnly]) (fun h => absurd h.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- `publicItem` if 'u slučajevima posebno propisanim ovim Zakonom' means only items that name flats: streets and the like are left. -/
def publicItemWithoutFlats : Norm Case Nat :=
  { publicItem with scope := fun s => publicItem.scope s ∧ s.place = .street }

/-- Reading C. Then no case falls under both items. -/
theorem no_common_case_if_only_items_on_flats (s : Case) : ¬ (publicItemWithoutFlats.applies s ∧ flatItem.applies s) := by
  intro ⟨⟨⟨_, hs⟩, _⟩, ⟨hf, _⟩⟩
  have h := hf.2.1
  rw [hs] at h
  simp at h

/-! Two misdemeanours. FBiH Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25) čl. 24 st. 1: 'Ukoliko okrivljeni jednom
ili sa više radnji počini više prekršaja, novčana kazna utvrdit će se za svaki pojedini prekršaj …'. -/

/-- The item a fine is fixed under, were they two misdemeanours. -/
inductive Offence where
  | inPublic
  | inFlat
  deriving DecidableEq, Repr

/-- A fine fixed for each of two misdemeanours, in KM. -/
abbrev Fixing := Offence → Nat

def publicItemIfTwo : Norm Case Fixing :=
  { source := publicItem.source, scope := publicItem.scope, exceptions := publicItem.exceptions
    deontic := .duty fun _ f => f .inPublic = 100 }

def flatItemIfTwo : Norm Case Fixing :=
  { source := flatItem.source, scope := flatItem.scope, exceptions := flatItem.exceptions
    deontic := .duty fun _ f => 200 ≤ f .inFlat ∧ f .inFlat ≤ 500 }

/-- Each item bounding the fine for its own misdemeanour only: a pair of fines keeps both. -/
theorem no_collision_if_two (s : Case) : ¬ Collide publicItemIfTwo flatItemIfTwo s := by
  intro ⟨_, _, h⟩
  exact h (fun o => match o with | .inPublic => 100 | .inFlat => 200) ⟨rfl, ⟨by decide, by decide⟩⟩

end BihLaw.Findings.Bih2963
