import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2964: far too loud music on the balcony of a flat: at most 500 KM (HNK čl. 5 st. 2 tač. a) vs up to 1.000 KM (čl. 5 st. 4 tač. h with čl. 3 tač. b)

Zakon o javnom redu i miru of Hercegovačko-neretvanski kanton (Službene novine Hercegovačko-neretvanskog kantona 9/09, in `corpus/`). Formalized in MH-2850.

Modelling choices.
* A balcony is read as an outer part of the flat (čl. 3 tač. b) and as part of 'stan' (čl. 5 st. 2 tač. a).
* Čl. 3 tač. b counts it as a public place only when it can be seen from one and order is disturbed by music or shouting, 'u slučajevima posebno
  propisanim ovim Zakonom'. These words are read as the cases in which the law punishes that noise. If they ask for an item that names flats, only
  čl. 5 st. 2 tač. a is left and nothing collides (`no_common_case_if_only_items_on_flats`).
* Order disturbed by noise is read as people upset by it in the public place ('uznemirava građane i remeti javni red i mir', čl. 3 tač. j).
* 'Preglasna muzika' is music above the permitted level, also from dwellings ('stambenih objekata', čl. 3 tač. j): the same words in both items.
* 'Bez odobrenja ili suprotno odobrenju' in tač. h is read with every way of making music before it. Were it to belong to the last ones only, tač. h
  would reach more, and the witness, who has no approval, would still be under it.
* A range leaves the amount in it to the court: st. 4 is written as the permission to fine 500–1.000 KM, st. 2 as the duty to stay within 200–500 KM (as in
  BIH-0096). As two duties the ranges meet at 500 KM.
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
  B. the definition's sentence on flats compared alone, on too loud music: that is strictly narrower than noise in a flat, and the range of st. 4
     prevails (`settled_if_sentence_on_flats_compared_alone`).
-/

namespace BihLaw.Findings.Bih2964

/-- `outer`: an outer part of a flat in a residential building (balcony, terrace); `inner`: a room in it. -/
inductive Place where
  | street
  | outer
  | inner
  deriving DecidableEq, Repr

/-- What the person does. `loudMusic`: music above the permitted level (čl. 3 tač. j); `otherMusic`: performing or playing songs or texts that are not
above it; `shouting` and `banging`: above the permitted level (čl. 3 tač. k). -/
inductive Act where
  | loudMusic
  | otherMusic
  | shouting
  | banging
  deriving DecidableEq, Repr

/-- One act of noise or disorder by one person. -/
structure Case where
  place : Place
  /-- In view of a public place ('dostupna vidiku s javnog mjesta'). -/
  visible : Bool
  act : Act
  /-- Without the authority's approval or against it. -/
  withoutApproval : Bool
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

/-- Čl. 5 st. 4 tač. h: "Novčanom kaznom od 500,00 - 1.000,00 KM će se kazniti za prekršaj : … ko na javnom mjestu remeti javni red i mir puštanjem
preglasne muzike, izvođenjem ili reprodukcijom teksta, pjesama i muzike, bez odobrenja ili suprotno odobrenju nadležnog organa". Čl. 3 tač. b: "Vanjski dijelovi kuće i stana u stambenim zgradama izuzetno se smatraju
javnim mjestom, ako su dostupna vidiku s javnog mjesta, jedino pod uvjetom kada se u njima ili iz njih muzikom, galamom i vikom narušava javni red i
mir u slučajevima posebno propisanim ovim Zakonom."

Conditions: a street or another public place, or an outer part of a flat in view of one; music or songs without approval; order disturbed. Allowed: any
fine from 500 to 1.000 KM. -/
def publicItem : Norm Case Nat :=
  { source := lawSource "čl. 5 st. 4 tač. h, čl. 3 tač. b"
    scope := fun s => s.privateAdult = true ∧ s.citizensUpset = true ∧ s.withoutApproval = true ∧
      (s.place = .street ∨ (s.place = .outer ∧ s.visible = true)) ∧
      (s.act = .loudMusic ∨ s.act = .otherMusic)
    deontic := .permission fun _ c => 500 ≤ c ∧ c ≤ 1000 }

/-- Čl. 5 st. 2 tač. a: "Novčanom kaznom od 200,00 - 500,00 KM će se kazniti za prekršaj: … ko u stanu stvara ili izaziva nepotrebnu buku galamom,
lupanjem ili puštanjem preglasne muzike uslijed čega dolazi do negodovanja i uznemirenja građana ili stanara u stambenoj zgradi".

Conditions: a flat, its balcony included; noise by shouting, banging or too loud music; citizens or tenants upset. -/
def flatItem : Norm Case Nat :=
  { source := lawSource "čl. 5 st. 2 tač. a"
    scope := fun s => s.privateAdult = true ∧ (s.place = .outer ∨ s.place = .inner) ∧
      (s.act = .shouting ∨ s.act = .banging ∨ s.act = .loudMusic) ∧
      (s.citizensUpset = true ∨ s.tenantsUpset = true)
    deontic := .duty fun s c => (200 ≤ c ∧ c ≤ 500) ∨ (s.mitigated = true ∧ 30 ≤ c ∧ c ≤ 500) }

/-- Without approval someone plays music above the permitted level from a loudspeaker on a balcony in view of the street; passers-by and neighbours are upset. -/
def witness : Case :=
  { place := .outer, visible := true, act := .loudMusic, withoutApproval := true, citizensUpset := true, tenantsUpset := true,
    privateAdult := true, mitigated := false }

/-- The same music in a square: under st. 4 only. -/
def inTheStreet : Case :=
  { place := .street, visible := true, act := .loudMusic, withoutApproval := true, citizensUpset := true, tenantsUpset := false,
    privateAdult := true, mitigated := false }

/-- The same music in a room, and only the tenants are upset: under st. 2 only. -/
def insideOnly : Case :=
  { place := .inner, visible := false, act := .loudMusic, withoutApproval := true, citizensUpset := false, tenantsUpset := true,
    privateAdult := true, mitigated := false }

theorem collide : Collide publicItem flatItem witness :=
  ⟨⟨by simp [publicItem, witness], by simp [publicItem, witness]⟩, ⟨by simp [flatItem, witness], by simp [flatItem, witness]⟩, ⟨800, ⟨by decide, by decide⟩, by simp [witness]⟩⟩

theorem public_not_narrower : ¬ MoreSpecific publicItem flatItem :=
  not_moreSpecific_of (t := inTheStreet) (by simp [publicItem, flatItem, inTheStreet]) (by simp [publicItem, flatItem, inTheStreet])

theorem flat_not_narrower : ¬ MoreSpecific flatItem publicItem :=
  not_moreSpecific_of (t := insideOnly) (by simp [publicItem, flatItem, insideOnly]) (by simp [publicItem, flatItem, insideOnly])

/-- The witness in words: a loudspeaker on a balcony in view of the street, music above the permitted level, no approval, no mitigating circumstances. By
čl. 3 tač. b the balcony is a public place, since music from it disturbs order, so the court may fine 800 KM (čl. 5 st. 4 tač. h); it is also part of a flat,
and for too loud music there the fine may not pass 500 KM (st. 2 tač. a). Music in a square falls under st. 4 only, music in a room heard only by tenants
under st. 2 only: the conditions cross. -/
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

/-- `publicItem` on the definition's sentence about outer parts of flats alone, and on too loud music alone. -/
def publicItemOnFlats : Norm Case Nat :=
  { publicItem with scope := fun s => publicItem.scope s ∧ s.place = .outer ∧ s.act = .loudMusic }

/-- Reading B. Too loud music on an exposed balcony is always noise in a flat, and not the reverse: compared so, st. 4 is the special rule. -/
theorem settled_if_sentence_on_flats_compared_alone : Settled publicItemOnFlats flatItem :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, Or.inl h.2.1, Or.inr (Or.inr h.2.2), Or.inl h.1.2.1⟩, insideOnly, by simp [flatItem, insideOnly], by simp [publicItemOnFlats, publicItem, insideOnly]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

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
    deontic := .permission fun _ f => 500 ≤ f .inPublic ∧ f .inPublic ≤ 1000 ∧ 200 ≤ f .inFlat ∧ f .inFlat ≤ 500 }

def flatItemIfTwo : Norm Case Fixing :=
  { source := flatItem.source, scope := flatItem.scope, exceptions := flatItem.exceptions
    deontic := .duty fun _ f => 200 ≤ f .inFlat ∧ f .inFlat ≤ 500 }

/-- Each item bounding the fine for its own misdemeanour only: whatever the one allows for its misdemeanour can stand beside a fine the other
orders for its own. -/
theorem no_collision_if_two (s : Case) : ¬ Collide publicItemIfTwo flatItemIfTwo s := by
  intro ⟨_, _, f, h, hn⟩
  exact hn h.2.2

end BihLaw.Findings.Bih2964
