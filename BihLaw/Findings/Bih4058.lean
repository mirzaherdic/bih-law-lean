import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4058: shouting from the balcony of a flat: exactly 100 KM (TK čl. 3 st. 1 tač. 1 with čl. 2 and 4) vs up to 1.000 KM (čl. 3 st. 1 tač. 22)

Zakon o javnom redu i miru of Tuzlanski kanton (Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21, amendments applied in `corpus/`).
Formalized in MH-3548, on the shape of the balcony findings of MH-2850.

Modelling choices.
* A balcony is read as part of 'stan' (tač. 22), and 'vika' and 'galama' as the same loud shouting.
* Two provisions take tač. 1 to a balcony. Čl. 2 st. 1 tač. 2 counts 'svako drugo mjesto ako je dostupno vidiku sa javnog mjesta (balkoni, terase …)' as a public
  place, and čl. 4 tač. 3 has the offences of tač. 1 to 10 (and some others, not tač. 22) done also 'na drugim mjestima kad je usljed blizine ili izloženosti
  vidiku izvršenom radnjom narušen javni red i mir'.
* 'U slučajevima posebno propisanim ovim Zakonom' in čl. 2 may go with flats alone, or with balconies too and ask for a case named by the law. Čl. 4 names tač. 1,
  so the result does not depend on it (`conflict_by_cl4_alone`). Only if the 'druga mjesta' of čl. 4 also left out flats would nothing collide
  (`no_common_case_if_flats_left_out`).
* Order disturbed by noise is read as people upset by it in the public place.
* 'Nepotrebna buka' (tač. 22) is not defined: a condition of its own (`needless`). The witness shouts for no reason at night.
* Tač. 22 is written as the permission to fine 100–1.000 KM, tač. 1 as the duty to fine 100 KM. As two duties they meet at 100 KM.
* One misdemeanour or two (FBiH Zakon o prekršajima čl. 2 st. 1, 12, 24; docs/method, 'Two fine ranges for one act'). Both items stand in one law of one
  canton, so čl. 12 st. 3 does not separate them. They punish the same person for the same sound, heard by the same people. Read as one misdemeanour, so
  both amounts bound the one fine. An inference: `no_collision_if_two`.
* Čl. 19 of that law lets a fine go below the lowest amount in mitigating circumstances, down to the 30 KM of čl. 22 st. 4: encoded, and the witness has none.
* The person is an adult who acts as a private person. Common rooms (čl. 4 tač. 2) are left out.
* Priority. One act, so *posterior* does not order the items, and none has a clause. Compared whole, their conditions cross. Other comparisons are open to a
  court, and no words decide:
  A. tač. 22 as the special rule for the noise it describes (`not_genuine_if_flat_rule_special`). For it: it names the dwelling, and with 'građana ili
     stanara' perhaps also those outside the building. Against it: čl. 4 takes tač. 1, by its number, to places exposed to view and makes no exception.
  B. the rules on other places compared alone: they also reach insolent behaviour on a balcony, so the conditions still cross
     (`conflict_if_other_places_compared_alone`). Only if shouting is also taken apart from the other behaviour of tač. 1 is that the narrower rule, and the
     100 KM prevail (`settled_if_shouting_in_flats_compared_alone`).
-/

namespace BihLaw.Findings.Bih4058

/-- `outer`: a balcony or terrace of a flat; `inner`: a room in it. -/
inductive Place where
  | street
  | outer
  | inner
  deriving DecidableEq, Repr

/-- What the person does. `insolence`: insolent behaviour without noise. -/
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
  /-- In view of a public place ('dostupno vidiku', 'izloženost vidiku'). -/
  visible : Bool
  /-- So near a public place that the act disturbs order there ('usljed blizine'). -/
  near : Bool
  act : Act
  /-- The noise is needless ('nepotrebna buka'). -/
  needless : Bool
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
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21", article }

/-- Tač. 1 with the places given: `places` is what counts as, or like, a public place. -/
def publicItemAt (article : String) (places : Case → Prop) : Norm Case Nat :=
  { source := lawSource article
    scope := fun s => s.privateAdult = true ∧ s.citizensUpset = true ∧ places s ∧
      (s.act = .quarrel ∨ s.act = .shouting ∨ s.act = .insolence)
    deontic := .duty fun s c => c = 100 ∨ (s.mitigated = true ∧ 30 ≤ c ∧ c ≤ 100) }

/-- Čl. 3 st. 1 tač. 1: "ko na javnom mjestu narušava javni red i mir svađom, vikom ili drskim ponašanjem". Čl. 7 st. 1 tač. 1: "novčanom kaznom od 100,00 KM".
Čl. 2 tač. 2: "Kao javno mjesto smatra se i svako drugo mjesto ako je dostupno vidiku sa javnog mjesta (balkoni, terase, dvorišta i dr.), te stanovi u stambenim
zgradama, kada se u njima ili iz njih narušava javni red i mir u slučajevima posebno propisanim ovim Zakonom". Čl. 4: "Prekršaji javnog reda i mira iz člana 3.
stav 1. tački od 1. do 10. … su i kada je prekršaj izvršen: … 3. na drugim mjestima kad je usljed blizine ili izloženosti vidiku izvršenom radnjom narušen
javni red i mir."

Conditions: a public place, or another place in view of one or near one; a quarrel, shouting or insolent behaviour; order disturbed. -/
def publicItem : Norm Case Nat :=
  publicItemAt "čl. 3 st. 1 tač. 1, čl. 2 st. 1 tač. 2, čl. 4 tač. 3, čl. 7 st. 1 tač. 1"
    fun s => s.place = .street ∨ s.visible = true ∨ s.near = true

/-- Čl. 3 st. 1 tač. 22: "ko u stanu stvara ili izaziva nepotrebnu buku galamom, lupanjem ili puštanjem pretjerano glasne muzike, usljed čega dolazi do
negodovanja i uznemirenja građana ili stanara u stambenoj zgradi". Čl. 7 st. 1 tač. 2: "novčanom kaznom od 100,00 do 1.000,00 KM".

Conditions: a flat, its balcony included; needless noise by shouting, banging or too loud music; citizens or tenants upset. Allowed: any fine from 100 to
1.000 KM. -/
def flatItem : Norm Case Nat :=
  { source := lawSource "čl. 3 st. 1 tač. 22, čl. 7 st. 1 tač. 2"
    scope := fun s => s.privateAdult = true ∧ (s.place = .outer ∨ s.place = .inner) ∧ s.needless = true ∧
      (s.act = .shouting ∨ s.act = .banging ∨ s.act = .loudMusic) ∧
      (s.citizensUpset = true ∨ s.tenantsUpset = true)
    deontic := .permission fun _ c => 100 ≤ c ∧ c ≤ 1000 }

/-- At night someone shouts for no reason on a balcony in view of the street and upsets passers-by and neighbours. -/
def witness : Case :=
  { place := .outer, visible := true, near := true, act := .shouting, needless := true, citizensUpset := true, tenantsUpset := true,
    privateAdult := true, mitigated := false }

/-- The same shouting in the street: under tač. 1 only. -/
def inTheStreet : Case := { witness with place := .street }

/-- The same shouting in a room, and only the tenants are upset: under tač. 22 only. -/
def insideOnly : Case := { witness with place := .inner, visible := false, near := false, citizensUpset := false }

theorem collide : Collide publicItem flatItem witness :=
  ⟨⟨by simp [publicItem, publicItemAt, witness], by simp [publicItem, publicItemAt, witness]⟩,
    ⟨by simp [flatItem, witness], by simp [flatItem, witness]⟩, ⟨600, ⟨by decide, by decide⟩, by simp [witness]⟩⟩

theorem public_not_narrower : ¬ MoreSpecific publicItem flatItem :=
  not_moreSpecific_of (t := inTheStreet) (by simp [publicItem, publicItemAt, inTheStreet, witness]) (by simp [flatItem, inTheStreet, witness])

theorem flat_not_narrower : ¬ MoreSpecific flatItem publicItem :=
  not_moreSpecific_of (t := insideOnly) (by simp [flatItem, insideOnly, witness]) (by simp [publicItem, publicItemAt, insideOnly, witness])

/-- The witness in words: needless shouting at night on a balcony in view of the street, without mitigating circumstances. It is noise in a flat, so the court
may fine 600 KM (tač. 22); by čl. 2 and čl. 4 tač. 3 it is also shouting under tač. 1, for which the fine is exactly 100 KM. Shouting in the street falls
under tač. 1 only, shouting in a room heard only by tenants under tač. 22 only: the conditions cross. -/
theorem conflict : GenuineConflict publicItem flatItem :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl public_not_narrower flat_not_narrower
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings the words leave open -/

/-- Tač. 1 if čl. 2 leaves balconies out because no item names them: čl. 4 tač. 3 still reaches them. -/
def publicItemByCl4 : Norm Case Nat :=
  publicItemAt "čl. 3 st. 1 tač. 1, čl. 4 tač. 3, čl. 7 st. 1 tač. 1"
    fun s => s.place = .street ∨ (s.place ≠ .street ∧ (s.near = true ∨ s.visible = true))

/-- The narrow reading of 'u slučajevima posebno propisanim ovim Zakonom' changes nothing. -/
theorem conflict_by_cl4_alone : GenuineConflict publicItemByCl4 flatItem :=
  ⟨witness, ⟨⟨by simp [publicItemByCl4, publicItemAt, witness], by simp [publicItemByCl4, publicItemAt, witness]⟩, collide.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := inTheStreet) (by simp [publicItemByCl4, publicItemAt, inTheStreet, witness]) (by simp [flatItem, inTheStreet, witness]))
      (not_moreSpecific_of (t := insideOnly) (by simp [flatItem, insideOnly, witness]) (by simp [publicItemByCl4, publicItemAt, insideOnly, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Tač. 1 if neither čl. 2 nor the 'druga mjesta' of čl. 4 reached flats. -/
def publicItemWithoutFlats : Norm Case Nat :=
  publicItemAt "čl. 3 st. 1 tač. 1, čl. 7 st. 1 tač. 1" fun s => s.place = .street

/-- Reading C. Then no case falls under both items. -/
theorem no_common_case_if_flats_left_out (s : Case) : ¬ (publicItemWithoutFlats.applies s ∧ flatItem.applies s) := by
  intro ⟨⟨hp, _⟩, ⟨hf, _⟩⟩
  have hs : s.place = .street := hp.2.2.1
  have h := hf.2.1
  rw [hs] at h
  simp at h

/-- `publicItem` if the item on flats is the special rule for the noise it describes: an exception of the item on public places. No clause says so. -/
def publicItemIfFlatRuleSpecial : Norm Case Nat :=
  { publicItem with exceptions := { source := flatItem.source, holds := flatItem.scope } :: publicItem.exceptions }

/-- Reading A. If the item on flats takes all the noise it describes, nothing collides. -/
theorem not_genuine_if_flat_rule_special : ¬ GenuineConflict publicItemIfFlatRuleSpecial flatItem := by
  intro ⟨_, h⟩
  exact h.1.1.2 _ (List.mem_cons_self ..) h.1.2.1.1

/-- `publicItem` on other places alone, here a flat. -/
def publicItemOnFlats : Norm Case Nat :=
  { publicItem with scope := fun s => publicItem.scope s ∧ (s.place = .outer ∨ s.place = .inner) }

/-- Insolent behaviour without noise on the balcony: under tač. 1 only. -/
def insolentOnBalcony : Case := { witness with act := .insolence, needless := false }

/-- Reading B. When only the rules on other places are compared, the conditions still cross and the conflict stays. -/
theorem conflict_if_other_places_compared_alone : GenuineConflict publicItemOnFlats flatItem :=
  ⟨witness, ⟨⟨⟨collide.1.1, Or.inl rfl⟩, collide.1.2⟩, collide.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := insolentOnBalcony) ⟨by simp [publicItem, publicItemAt, insolentOnBalcony, witness], Or.inl rfl⟩
        (by simp [flatItem, insolentOnBalcony, witness]))
      (not_moreSpecific_of (t := insideOnly) (by simp [flatItem, insideOnly, witness]) (fun h => absurd h.1.2.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- `publicItem` on needless shouting in a flat alone. -/
def shoutingInFlats : Norm Case Nat :=
  { publicItem with scope := fun s => publicItemOnFlats.scope s ∧ s.act = .shouting ∧ s.needless = true }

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
    deontic := .duty fun _ f => f .inPublic = 100 }

def flatItemIfTwo : Norm Case Fixing :=
  { source := flatItem.source, scope := flatItem.scope, exceptions := flatItem.exceptions
    deontic := .permission fun _ f => 100 ≤ f .inFlat ∧ f .inFlat ≤ 1000 ∧ f .inPublic = 100 }

/-- Each item bounding the fine for its own misdemeanour only: whatever the one allows for its misdemeanour can stand beside a fine the other orders for its
own. -/
theorem no_collision_if_two (s : Case) : ¬ Collide publicItemIfTwo flatItemIfTwo s := by
  intro ⟨_, _, _, h, hn⟩
  exact hn h.2.2

end BihLaw.Findings.Bih4058
