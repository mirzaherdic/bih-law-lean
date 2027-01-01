import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2969: shouting from the balcony of a flat at night: at most 300 KM (Kanton 10 čl. 4 st. 1 with čl. 2 st. 1 tač. b) vs up to 400 KM (čl. 8 st. 4)

Zakon o javnom redu i miru of Kanton 10 (Narodne novine Hercegbosanske županije 6/23, with the correction 7/23 applied in `corpus/`). Formalized in MH-2850.

Modelling choices.
* A balcony is read as part of 'stan' (čl. 8 st. 1), and 'vika' ('verbalno izražavanje jakog intenziteta', čl. 2 st. 1 tač. n) and 'galama' as the same loud shouting.
* By čl. 2 st. 1 tač. b an act is done in a public place also where the place can be seen or heard from one, balconies named, or its consequence came about
  there (`reachesPublic`). So a room heard in the street counts too.
* Order disturbed by noise is read as people upset by it in the public place ('uznemiruje građane i remeti javni red i mir', čl. 2 st. 1 tač. i).
* Exceptions in articles of their own: st. 10 (regular activities of religious communities) for čl. 8; st. 6 (group or mask) for st. 4, čl. 4 st. 2 (the same, and certain motives and victims) for čl. 4 st. 1.
* 'Buka' is sound above the permitted level (čl. 2 st. 1 tač. u). 'Vika' asks for no level.
* A range leaves the amount in it to the court: čl. 8 st. 4 is written as the permission to fine 200–400 KM, čl. 4 st. 1 as the duty to stay within 100–300 KM
  (as in BIH-0096). As two duties the ranges overlap from 200 to 300 KM and nothing collides. By day both fines are 100–300 KM.
* Shouting that makes noise may also fall under čl. 8 st. 3 ('stvaranjem buke na drugi način'), which is not part of this finding.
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
  B. the definition's sentence on places that are not public compared alone. Here this changes nothing: čl. 4 asks for no hour and no level of sound, so
     the conditions still cross (`conflict_if_sentence_on_flats_compared_alone`).
-/

namespace BihLaw.Findings.Bih2969

/-- `flat`: a flat, its balcony included; `common`: the common rooms of a residential building. -/
inductive Place where
  | street
  | flat
  | common
  deriving DecidableEq, Repr

/-- What the person does. `behaviour`: a quarrel, insults, indecent or insolent behaviour without shouting; `otherNoise`: banging, music or another sound. -/
inductive Act where
  | shouting
  | behaviour
  | otherNoise
  deriving DecidableEq, Repr

/-- One act of noise or disorder by one person. -/
structure Case where
  place : Place
  /-- Seen or heard from a public place, or with its consequence there (čl. 2 st. 1 tač. b). -/
  reachesPublic : Bool
  act : Act
  /-- Above the permitted level of sound (čl. 2 st. 1 tač. u). -/
  aboveLimit : Bool
  /-- From 15 to 17 or from 22 to 6 o'clock (čl. 8 st. 4). -/
  quietHours : Bool
  /-- Done in a group or masked (čl. 4 st. 2, čl. 8 st. 6), or with a motive or victim of čl. 4 st. 2. -/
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

/-- Čl. 4 st. 1: "Tko na javnom mjestu remeti javni red i mir svađom, vikom, vrijeđanjem,omalovažavanjem. nepristojnim ili drskim ponašanjem, kaznit će se
novčanom kaznom u iznosu od 100,00 KM do 300,00 KM." Čl. 2 st. 1 tač. b: "Prekršaj je počinjen na javnom mjestu i u situacijama kada su njegova obilježja ostvarena
na prostoru koji nema značaj javnog mjesta ako je to mjesto dostupno pogledu ili čujnosti s javnog mjesta (balkoni, terase, hodnici, dvorišta, i sl.) ili je
njegova posljedica nastupila na javnom mjestu …"

Conditions: a public place, or a place seen or heard from one; shouting or the other behaviour; order disturbed. Exception: the graver forms of st. 2. -/
def publicItem : Norm Case Nat :=
  { source := lawSource "čl. 4 st. 1, čl. 2 st. 1 tač. b"
    scope := fun s => s.privateAdult = true ∧ s.citizensUpset = true ∧ (s.place = .street ∨ s.reachesPublic = true) ∧
      (s.act = .shouting ∨ s.act = .behaviour)
    exceptions := [{ source := lawSource "čl. 4 st. 2", holds := fun s => s.graver = true }]
    deontic := .duty fun s c => (100 ≤ c ∧ c ≤ 300) ∨ (s.mitigated = true ∧ 30 ≤ c ∧ c ≤ 300) }

/-- Čl. 8 st. 4: "Tko prekršaj iz stavka (1) ovog članka počini u vremenu od 15.00 do 17.00 i od 22.00 do 06.00 sati, kaznit će se novčanom kaznom od
200,00 KM do 400,00 KM." St. 1: "Tko u stanu ili zajedničkim prostorijama stvara ili izaziva buku galamom, lupanjem ili puštanjem preglasne glazbe ili na
drugi način, uslijed čega dolazi do negodovanja i uznemirenja građana ili stanara u stambenoj zgradi …"

Conditions: a flat or common rooms; sound above the permitted level; the hours; citizens or tenants upset. Allowed: any fine from 200 to 400 KM. -/
def flatItem : Norm Case Nat :=
  { source := lawSource "čl. 8 st. 4, st. 1"
    scope := fun s => s.privateAdult = true ∧ (s.place = .flat ∨ s.place = .common) ∧ s.quietHours = true ∧ s.aboveLimit = true ∧
      (s.act = .shouting ∨ s.act = .otherNoise) ∧ (s.citizensUpset = true ∨ s.tenantsUpset = true)
    exceptions := [{ source := lawSource "čl. 8 st. 6", holds := fun s => s.graver = true }, { source := lawSource "čl. 8 st. 10", holds := fun s => s.worship = true }]
    deontic := .permission fun _ c => 200 ≤ c ∧ c ≤ 400 }

/-- At 23 o'clock someone shouts above the permitted level on a balcony above a street; passers-by and neighbours are upset. -/
def witness : Case :=
  { place := .flat, reachesPublic := true, act := .shouting, aboveLimit := true, quietHours := true, graver := false, worship := false,
    citizensUpset := true, tenantsUpset := true, privateAdult := true, mitigated := false }

/-- The same shouting in the street: under čl. 4 only. -/
def inTheStreet : Case :=
  { place := .street, reachesPublic := true, act := .shouting, aboveLimit := true, quietHours := true, graver := false, worship := false,
    citizensUpset := true, tenantsUpset := false, privateAdult := true, mitigated := false }

/-- The same shouting in a room, heard by the tenants only: under čl. 8 only. -/
def insideOnly : Case :=
  { place := .flat, reachesPublic := false, act := .shouting, aboveLimit := true, quietHours := true, graver := false, worship := false,
    citizensUpset := false, tenantsUpset := true, privateAdult := true, mitigated := false }

theorem collide : Collide publicItem flatItem witness :=
  ⟨⟨by simp [publicItem, witness], by simp [publicItem, witness]⟩, ⟨by simp [flatItem, witness], by simp [flatItem, witness]⟩, ⟨380, ⟨by decide, by decide⟩, by simp [witness]⟩⟩

theorem public_not_narrower : ¬ MoreSpecific publicItem flatItem :=
  not_moreSpecific_of (t := inTheStreet) (by simp [publicItem, flatItem, inTheStreet]) (by simp [publicItem, flatItem, inTheStreet])

theorem flat_not_narrower : ¬ MoreSpecific flatItem publicItem :=
  not_moreSpecific_of (t := insideOnly) (by simp [publicItem, flatItem, insideOnly]) (by simp [publicItem, flatItem, insideOnly])

/-- The witness in words: at 23 o'clock one person shouts above the permitted level on a balcony above the street, without mitigating circumstances. It is noise in
a flat within the hours of čl. 8 st. 4, so the court may fine 380 KM; the balcony can be seen and heard from the street, so by čl. 2 the act is also shouting in a
public place, for which čl. 4 st. 1 allows at most 300 KM. Shouting in the street falls under čl. 4 only, shouting heard only inside the building under čl. 8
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

/-- `publicItem` on the definition's sentence about other places alone, here a flat. -/
def publicItemOnFlats : Norm Case Nat :=
  { publicItem with scope := fun s => publicItem.scope s ∧ s.place = .flat }

/-- The same shouting on the balcony at noon: under čl. 4 and not under čl. 8 st. 4. -/
def atNoon : Case := { witness with quietHours := false }

/-- Reading B. Also when only the sentence on other places is compared, the conditions cross and the conflict stays. -/
theorem conflict_if_sentence_on_flats_compared_alone : GenuineConflict publicItemOnFlats flatItem :=
  ⟨witness, ⟨⟨⟨collide.1.1, rfl⟩, collide.1.2⟩, collide.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := atNoon) ⟨by simp [publicItem, atNoon, witness], rfl⟩ (by simp [flatItem, atNoon, witness]))
      (not_moreSpecific_of (t := insideOnly) (by simp [publicItem, flatItem, insideOnly]) (fun h => absurd h.1.2.2.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩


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
    deontic := .permission fun _ f => 200 ≤ f .inFlat ∧ f .inFlat ≤ 400 ∧ 100 ≤ f .inPublic ∧ f .inPublic ≤ 300 }

/-- Each item bounding the fine for its own misdemeanour only: whatever the one allows for its misdemeanour can stand beside a fine the other
orders for its own. -/
theorem no_collision_if_two (s : Case) : ¬ Collide publicItemIfTwo flatItemIfTwo s := by
  intro ⟨_, _, f, h, hn⟩
  exact hn h.2.2

end BihLaw.Findings.Bih2969
