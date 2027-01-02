import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4056: shouting from the balcony of a flat: at most 300 KM (USK čl. 7 st. 1 tač. 1 with čl. 3 st. 2) vs up to 700 KM (čl. 7 st. 1 tač. 31)

Zakon o javnom redu i miru of Unsko-sanski kanton (Službeni glasnik Unsko-sanskog kantona 15/10, in `corpus/`). Formalized in MH-3548, on the shape of
the balcony findings of MH-2850.

Modelling choices.
* A balcony is read as part of 'stan' (tač. 31), and 'vika' and 'galama' as the same loud shouting.
* Čl. 3 st. 2 speaks of every 'prekršaj iz ovog zakona': it is deemed done in a public place where the place is in view of one, balconies named, or the
  consequence came about in one. So a room whose shouting upsets the street counts too. It has no words such as 'u slučajevima posebno propisanim'.
* Order disturbed by noise is read as people upset by it in the public place; that is also the consequence of čl. 3 st. 2.
* 'Prekomjerna buka' (tač. 31) is not defined: a condition of its own (`excessive`). Tač. 1 asks for no measure. The witness shouts loudly at night.
* A range leaves the amount in it to the court: tač. 31 is written as the permission to fine 300–700 KM, tač. 1 as the duty to stay within 100–300 KM (as in
  BIH-0096). As two duties the ranges meet at 300 KM.
* One misdemeanour or two (FBiH Zakon o prekršajima čl. 2 st. 1, 12, 24; docs/method, 'Two fine ranges for one act'). Both items stand in one law of one
  canton, so čl. 12 st. 3 does not separate them. They punish the same person for the same sound, heard by the same people. Read as one misdemeanour, so
  both ranges bound the one fine. An inference: `no_collision_if_two`.
* Čl. 19 of that law lets a fine go below the lowest amount in mitigating circumstances, down to the 30 KM of čl. 22 st. 4: encoded, and the witness has none.
* The person is an adult who acts as a private person. Common rooms (čl. 3 st. 3) are left out.
* Priority. One act, so *posterior* does not order the items, and none has a clause. Compared whole, their conditions cross. Other comparisons are open to a
  court, and no words decide:
  A. tač. 31 as the special rule for the noise it describes (`not_genuine_if_flat_rule_special`). For it: it names the dwelling, and with 'građana ili
     stanara' also those outside the building. Against it: čl. 3 st. 2 covers every offence of the law and makes no exception.
  B. the rule of čl. 3 st. 2 compared alone, apart from streets and squares: it also reaches insolent behaviour on a balcony, so the conditions still cross
     (`conflict_if_other_places_compared_alone`). Only if shouting is also taken apart from the other behaviour of tač. 1 is that the narrower rule, and the
     100–300 KM prevail (`settled_if_shouting_in_flats_compared_alone`).
-/

namespace BihLaw.Findings.Bih4056

/-- `outer`: a balcony or terrace of a flat; `inner`: a room in it. -/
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
  /-- In view of a public place ('dostupno pogledu sa javnog mjesta'). -/
  visible : Bool
  act : Act
  /-- The noise is excessive ('prekomjerna buka'). -/
  excessive : Bool
  /-- People in the public place are upset, so that order is disturbed there. -/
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
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/10", article }

/-- Čl. 7 st. 1 tač. 1: "Ko na javnom mjestu narušava javni red i mir svađom, vikom, nepristojnim ili drskim ponašanjem". Čl. 12 st. 1: "novčanom kaznom od
100 do 300 KM". Čl. 3 st. 2: "Smatrat će se da je prekršaj iz ovog zakona izvršen na javnom mjestu i kada je radnja izvršena na mjestu koje se u smislu stava
(1) ovog člana ne smatra javnim mjestom, ako je to mjesto dostupno pogledu sa javnog mjesta (balkon, terasa, hodnik, stepenište, dvorište i sl.) ili ako je
posljedica nastupila na javnom mjestu."

Conditions: a public place, or another place in view of one or with the consequence there; a quarrel, shouting or indecent behaviour; order disturbed. -/
def publicItem : Norm Case Nat :=
  { source := lawSource "čl. 7 st. 1 tač. 1, čl. 3 st. 2, čl. 12 st. 1"
    scope := fun s => s.privateAdult = true ∧ s.citizensUpset = true ∧
      (s.place = .street ∨ s.visible = true ∨ s.citizensUpset = true) ∧
      (s.act = .quarrel ∨ s.act = .shouting ∨ s.act = .insolence)
    deontic := .duty fun s c => (100 ≤ c ∧ c ≤ 300) ∨ (s.mitigated = true ∧ 30 ≤ c ∧ c ≤ 300) }

/-- Čl. 7 st. 1 tač. 31: "Ko u stanu stvara prekomjernu buku galamom, lupanjem ili puštanjem preglasne muzike usljed čega dolazi do uznemiravanja ili
negodovanja građana ili stanara". Čl. 12 st. 3: "novčanom kaznom od 300 do 700 KM".

Conditions: a flat, its balcony included; excessive noise by shouting, banging or too loud music; citizens or tenants upset. Allowed: any fine from 300 to
700 KM. -/
def flatItem : Norm Case Nat :=
  { source := lawSource "čl. 7 st. 1 tač. 31, čl. 12 st. 3"
    scope := fun s => s.privateAdult = true ∧ (s.place = .outer ∨ s.place = .inner) ∧ s.excessive = true ∧
      (s.act = .shouting ∨ s.act = .banging ∨ s.act = .loudMusic) ∧
      (s.citizensUpset = true ∨ s.tenantsUpset = true)
    deontic := .permission fun _ c => 300 ≤ c ∧ c ≤ 700 }

/-- At night someone shouts loudly on a balcony in view of the street and upsets passers-by and neighbours. -/
def witness : Case :=
  { place := .outer, visible := true, act := .shouting, excessive := true, citizensUpset := true, tenantsUpset := true,
    privateAdult := true, mitigated := false }

/-- The same shouting in the street: under tač. 1 only. -/
def inTheStreet : Case := { witness with place := .street }

/-- The same shouting in a room, and only the tenants are upset: under tač. 31 only. -/
def insideOnly : Case := { witness with place := .inner, visible := false, citizensUpset := false }

theorem collide : Collide publicItem flatItem witness :=
  ⟨⟨by simp [publicItem, witness], by simp [publicItem, witness]⟩, ⟨by simp [flatItem, witness], by simp [flatItem, witness]⟩,
    ⟨500, ⟨by decide, by decide⟩, by simp [witness]⟩⟩

theorem public_not_narrower : ¬ MoreSpecific publicItem flatItem :=
  not_moreSpecific_of (t := inTheStreet) (by simp [publicItem, inTheStreet, witness]) (by simp [flatItem, inTheStreet, witness])

theorem flat_not_narrower : ¬ MoreSpecific flatItem publicItem :=
  not_moreSpecific_of (t := insideOnly) (by simp [flatItem, insideOnly, witness]) (by simp [publicItem, insideOnly, witness])

/-- The witness in words: loud shouting at night on a balcony in view of the street, without mitigating circumstances. It is excessive noise in a flat, so the
court may fine 500 KM (tač. 31); by čl. 3 st. 2 it is also shouting in a public place, for which the fine may not pass 300 KM (tač. 1). Shouting in the street
falls under tač. 1 only, shouting in a room heard only by tenants under tač. 31 only: the conditions cross. -/
theorem conflict : GenuineConflict publicItem flatItem :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl public_not_narrower flat_not_narrower
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings the words leave open -/

/-- `publicItem` if the item on flats is the special rule for the noise it describes: an exception of the item on public places. No clause says so. -/
def publicItemIfFlatRuleSpecial : Norm Case Nat :=
  { publicItem with exceptions := { source := flatItem.source, holds := flatItem.scope } :: publicItem.exceptions }

/-- Reading A. If the item on flats takes all the noise it describes, nothing collides. -/
theorem not_genuine_if_flat_rule_special : ¬ GenuineConflict publicItemIfFlatRuleSpecial flatItem := by
  intro ⟨_, h⟩
  exact h.1.1.2 _ (List.mem_cons_self ..) h.1.2.1.1

/-- `publicItem` on the places of čl. 3 st. 2 alone, here a flat. -/
def publicItemOnFlats : Norm Case Nat :=
  { publicItem with scope := fun s => publicItem.scope s ∧ (s.place = .outer ∨ s.place = .inner) }

/-- Insolent behaviour without noise on the balcony: under tač. 1 only. -/
def insolentOnBalcony : Case := { witness with act := .insolence, excessive := false }

/-- Reading B. When only the rule on other places is compared, the conditions still cross and the conflict stays. -/
theorem conflict_if_other_places_compared_alone : GenuineConflict publicItemOnFlats flatItem :=
  ⟨witness, ⟨⟨⟨collide.1.1, Or.inl rfl⟩, collide.1.2⟩, collide.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := insolentOnBalcony) ⟨by simp [publicItem, insolentOnBalcony, witness], Or.inl rfl⟩
        (by simp [flatItem, insolentOnBalcony, witness]))
      (not_moreSpecific_of (t := insideOnly) (by simp [flatItem, insideOnly, witness]) (fun h => absurd h.1.2.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- `publicItem` on excessive shouting in a flat alone. -/
def shoutingInFlats : Norm Case Nat :=
  { publicItem with scope := fun s => publicItemOnFlats.scope s ∧ s.act = .shouting ∧ s.excessive = true }

/-- Reading B, one step further. If shouting is compared apart from the other behaviour too, tač. 1 is the narrower rule and prevails. -/
theorem settled_if_shouting_in_flats_compared_alone : Settled shoutingInFlats flatItem :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1.1, h.1.2, h.2.2, Or.inl h.2.1, Or.inl h.1.1.2.1⟩, insideOnly, by simp [flatItem, insideOnly, witness],
      fun h => absurd h.1.1.2.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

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
    deontic := .duty fun _ f => 100 ≤ f .inPublic ∧ f .inPublic ≤ 300 }

def flatItemIfTwo : Norm Case Fixing :=
  { source := flatItem.source, scope := flatItem.scope, exceptions := flatItem.exceptions
    deontic := .permission fun _ f => 300 ≤ f .inFlat ∧ f .inFlat ≤ 700 ∧ 100 ≤ f .inPublic ∧ f .inPublic ≤ 300 }

/-- Each item bounding the fine for its own misdemeanour only: whatever the one allows for its misdemeanour can stand beside a fine the other orders for its
own. -/
theorem no_collision_if_two (s : Case) : ¬ Collide publicItemIfTwo flatItemIfTwo s := by
  intro ⟨_, _, _, h, hn⟩
  exact hn h.2.2

end BihLaw.Findings.Bih4056
