import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2968: far too loud music on the balcony of a flat by day: 100–300 KM (Kanton 10 čl. 8 st. 1) vs 500–1.000 KM (čl. 8 st. 3 with čl. 2 st. 1 tač. b)

Zakon o javnom redu i miru of Kanton 10 (Narodne novine Hercegbosanske županije 6/23, with the correction 7/23 applied in `corpus/`). Formalized in MH-2850.

Modelling choices.
* A balcony is read as part of 'stan' (čl. 8 st. 1).
* By čl. 2 st. 1 tač. b an act is done in a public place also where the place can be seen or heard from one, balconies named, or its consequence came about
  there (`reachesPublic`). So a room heard in the street counts too.
* Order disturbed by noise is read as people upset by it in the public place ('uznemiruje građane i remeti javni red i mir', čl. 2 st. 1 tač. i).
* Exceptions in articles of their own: st. 10 (regular activities of religious communities) for čl. 8; st. 4 (certain hours) for st. 1; st. 5 (group or mask) for st. 3.
* 'Preglasna glazba' is music above the permitted level, also in flats (čl. 2 st. 1 tač. i): the same words in both paragraphs. 'Buka' is sound above it (tač. u).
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
     Also for it: this law has its own hours for flats (čl. 8 st. 4, 6). Against it: čl. 2 names balconies.
  B. the definition's sentence on places that are not public compared alone, on too loud music in a flat: that is strictly narrower than noise in a flat,
     and the range of st. 3 prevails (`settled_if_sentence_on_flats_compared_alone`).
-/

namespace BihLaw.Findings.Bih2968

/-- `flat`: a flat, its balcony included; `common`: the common rooms of a residential building. -/
inductive Place where
  | street
  | flat
  | common
  deriving DecidableEq, Repr

/-- What the person does. `unapprovedMusic`: music not above the permitted level, without the approval it needs; `otherNoise`: shouting, banging or
another sound above the permitted level. -/
inductive Act where
  | loudMusic
  | unapprovedMusic
  | otherNoise
  deriving DecidableEq, Repr

/-- One act of noise or disorder by one person. -/
structure Case where
  place : Place
  /-- Seen or heard from a public place, or with its consequence there (čl. 2 st. 1 tač. b). -/
  reachesPublic : Bool
  act : Act
  /-- From 15 to 17 or from 22 to 6 o'clock (čl. 8 st. 4). -/
  quietHours : Bool
  /-- Done in a group or masked (čl. 8 st. 5). -/
  graver : Bool
  /-- A regular activity of a religious community (čl. 8 st. 10). -/
  worship : Bool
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
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

/-- Čl. 8 st. 3: "Tko na javnom mjestu remeti javni red i mir puštanjem, izvođenjem ili reproduciranjem preglasne glazbe ili puštanjem, izvođenjem ili
reproduciranjem glazbe bez potrebnog odobrenja ili protivno odobrenju nadležnog tijela ili stvaranjem buke na drugi način,kaznit će se novčanom kaznom u
iznosu od 500.00 KM do 1.000,00 KM." Čl. 2 st. 1 tač. b: "Prekršaj je počinjen na javnom mjestu i u situacijama kada su njegova obilježja ostvarena
na prostoru koji nema značaj javnog mjesta ako je to mjesto dostupno pogledu ili čujnosti s javnog mjesta (balkoni, terase, hodnici, dvorišta, i sl.) ili je
njegova posljedica nastupila na javnom mjestu …"

Conditions: a public place, or a place seen or heard from one; any of the three ways (the whole type `Act`); order disturbed. -/
def publicItem : Norm Case Nat :=
  { source := lawSource "čl. 8 st. 3, čl. 2 st. 1 tač. b"
    scope := fun s => s.privateAdult = true ∧ s.citizensUpset = true ∧ (s.place = .street ∨ s.reachesPublic = true)
    exceptions := [{ source := lawSource "čl. 8 st. 5", holds := fun s => s.graver = true }, { source := lawSource "čl. 8 st. 10", holds := fun s => s.worship = true }]
    deontic := .duty fun s c => (500 ≤ c ∧ c ≤ 1000) ∨ (s.mitigated = true ∧ 30 ≤ c ∧ c ≤ 1000) }

/-- Čl. 8 st. 1: "Tko u stanu ili zajedničkim prostorijama stvara ili izaziva buku galamom, lupanjem ili puštanjem preglasne glazbe ili na drugi način,
uslijed čega dolazi do negodovanja i uznemirenja građana ili stanara u stambenoj zgradi, kaznit će se novčanom kaznom od 100,00 KM do 300,00 KM."

Conditions: a flat or common rooms; sound above the permitted level; citizens or tenants upset. Exception: the hours of st. 4, which has its own fine. -/
def flatItem : Norm Case Nat :=
  { source := lawSource "čl. 8 st. 1"
    scope := fun s => s.privateAdult = true ∧ (s.place = .flat ∨ s.place = .common) ∧
      (s.act = .loudMusic ∨ s.act = .otherNoise) ∧ (s.citizensUpset = true ∨ s.tenantsUpset = true)
    exceptions := [{ source := lawSource "čl. 8 st. 4", holds := fun s => s.quietHours = true }, { source := lawSource "čl. 8 st. 10", holds := fun s => s.worship = true }]
    deontic := .duty fun s c => (100 ≤ c ∧ c ≤ 300) ∨ (s.mitigated = true ∧ 30 ≤ c ∧ c ≤ 300) }

/-- At noon someone plays music above the permitted level from a loudspeaker on a balcony above a street; passers-by and neighbours are upset. -/
def witness : Case :=
  { place := .flat, reachesPublic := true, act := .loudMusic, quietHours := false, graver := false, worship := false,
    citizensUpset := true, tenantsUpset := true, privateAdult := true, mitigated := false }

/-- The same music in a square: under st. 3 only. -/
def inTheStreet : Case :=
  { place := .street, reachesPublic := true, act := .loudMusic, quietHours := false, graver := false, worship := false,
    citizensUpset := true, tenantsUpset := false, privateAdult := true, mitigated := false }

/-- The same music in a room, heard by the tenants only: under st. 1 only. -/
def insideOnly : Case :=
  { place := .flat, reachesPublic := false, act := .loudMusic, quietHours := false, graver := false, worship := false,
    citizensUpset := false, tenantsUpset := true, privateAdult := true, mitigated := false }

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

/-- The witness in words: at noon, a loudspeaker on a balcony above the street, music above the permitted level, one person, no mitigating circumstances. The
balcony can be seen and heard from the street, so by čl. 2 the act is done in a public place and the fine is at least 500 KM (čl. 8 st. 3); it is done in a flat
outside the hours of st. 4, and the fine is at most 300 KM (st. 1). Music in a square falls under st. 3 only, music heard only inside the building under st. 1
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

/-- `publicItem` on the definition's sentence about other places alone, here a flat, and on too loud music alone. -/
def publicItemOnFlats : Norm Case Nat :=
  { publicItem with scope := fun s => publicItem.scope s ∧ s.place = .flat ∧ s.act = .loudMusic }

/-- Reading B. Too loud music in a flat that disturbs order in a public place is always noise in a flat, and not the reverse: compared so, st. 3 is the
special rule. -/
theorem settled_if_sentence_on_flats_compared_alone : Settled publicItemOnFlats flatItem :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, Or.inl h.2.1, Or.inl h.2.2, Or.inl h.1.2.1⟩, insideOnly, by simp [flatItem, insideOnly], by simp [publicItemOnFlats, publicItem, insideOnly]⟩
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
    deontic := .duty fun _ f => 500 ≤ f .inPublic ∧ f .inPublic ≤ 1000 }

def flatItemIfTwo : Norm Case Fixing :=
  { source := flatItem.source, scope := flatItem.scope, exceptions := flatItem.exceptions
    deontic := .duty fun _ f => 100 ≤ f .inFlat ∧ f .inFlat ≤ 300 }

/-- Each item bounding the fine for its own misdemeanour only: a pair of fines keeps both. -/
theorem no_collision_if_two (s : Case) : ¬ Collide publicItemIfTwo flatItemIfTwo s := by
  intro ⟨_, _, h⟩
  exact h (fun o => match o with | .inPublic => 500 | .inFlat => 100) ⟨⟨by decide, by decide⟩, ⟨by decide, by decide⟩⟩

end BihLaw.Findings.Bih2968
