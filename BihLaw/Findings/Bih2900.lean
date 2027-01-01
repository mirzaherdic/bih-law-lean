import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2900: shouting from the balcony of a flat: exactly 50 KM (ŽZH čl. 9 st. 1 tač. a with čl. 2 st. 1 tač. a) vs 300–600 KM (čl. 10 st. 1 tač. g)

Zakon o javnom redu i miru of Zapadnohercegovačka županija (Narodne novine Županije Zapadnohercegovačke 4/09, in `corpus/`). Formalized in MH-2850.

Modelling choices.
* A balcony is read as part of the flat, and 'vika' (čl. 9) and 'galama' (čl. 10) as the same loud shouting.
* Čl. 2 st. 1 tač. a counts part of a house or flat as a public place where it is exposed to sight or hearing from a public place and the act
  disturbed public order. So a room from which one is heard in the street counts too, not the balcony alone.
* Order disturbed by noise is read as people upset by it in the public place ('uznemiruju građani i remeti javni red i mir', čl. 2 st. 1 tač. g).
* 'Nepotrebnu buku' (čl. 10) is a condition of both norms here: a shout with a good reason (a call for help) is no misdemeanour under čl. 9
  either (Zakon o prekršajima čl. 2 st. 3). The law does not define the word and names no level of sound.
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
  B. the definition's sentence on flats compared alone, as a fact apart from streets and squares: shouting in an exposed part of a flat is then
     strictly narrower than noise in a flat, and the 50 KM prevail (`settled_if_sentence_on_flats_compared_alone`). For it: 'Iznimno …'.
-/

namespace BihLaw.Findings.Bih2900

inductive Place where
  | street
  | flat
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
  /-- Exposed to sight or hearing from a public place ('zbog blizine i izloženosti vidiku ili slušnom opažanju s javnog mjesta'). -/
  exposed : Bool
  act : Act
  /-- The noise or behaviour has no good reason ('nepotrebnu'). -/
  needless : Bool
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
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article }

/-- Čl. 9 st. 1 tač. a: "Novčanom kaznom u iznosu od 50,00 KM kaznit će se za prekršaj: … tko na javnom mjestu remeti javni red i mir svađom,
vikom, nepristojnim ili drskim ponašanjem". Čl. 2 st. 1 tač. a: "Iznimno javnim mjestom se smatra dio kuće ili stana u stambenoj zgradi, kada je
zbog blizine i izloženosti vidiku ili slušnom opažanju s javnog mjesta i izvršenom radnjom narušen javni red i mir."

Conditions: a street or another public place, or an exposed part of a flat; quarrel, shouting or indecent behaviour; order disturbed. -/
def publicItem : Norm Case Nat :=
  { source := lawSource "čl. 9 st. 1 tač. a, čl. 2 st. 1 tač. a"
    scope := fun s => s.privateAdult = true ∧ s.needless = true ∧ s.citizensUpset = true ∧
      (s.place = .street ∨ (s.place = .flat ∧ s.exposed = true)) ∧
      (s.act = .quarrel ∨ s.act = .shouting ∨ s.act = .insolence)
    deontic := .duty fun s c => c = 50 ∨ (s.mitigated = true ∧ 30 ≤ c ∧ c ≤ 50) }

/-- Čl. 10 st. 1 tač. g: "Novčanom kaznom u iznosu od 300,00 do 600,00 KM kaznit će se za prekršaj: … tko u kući ili stanu stambene zgrade stvara
ili izaziva nepotrebnu buku galamom, lupanjem ili puštanjem pretjerano glasne glazbe zbog čega dolazi do negodovanja i uznemirenja građana ili
stanara u stambenoj zgradi".

Conditions: a flat; needless noise by shouting, banging or far too loud music; citizens or tenants upset. -/
def flatItem : Norm Case Nat :=
  { source := lawSource "čl. 10 st. 1 tač. g"
    scope := fun s => s.privateAdult = true ∧ s.needless = true ∧ s.place = .flat ∧
      (s.act = .shouting ∨ s.act = .banging ∨ s.act = .loudMusic) ∧
      (s.citizensUpset = true ∨ s.tenantsUpset = true)
    deontic := .duty fun s c => (300 ≤ c ∧ c ≤ 600) ∨ (s.mitigated = true ∧ 30 ≤ c ∧ c ≤ 600) }

/-- At night someone shouts on the balcony of a flat above a street and upsets passers-by and neighbours. -/
def witness : Case :=
  { place := .flat, exposed := true, act := .shouting, needless := true, citizensUpset := true, tenantsUpset := true,
    privateAdult := true, mitigated := false }

/-- Someone shouts in the street: under čl. 9 only. -/
def inTheStreet : Case :=
  { place := .street, exposed := true, act := .shouting, needless := true, citizensUpset := true, tenantsUpset := false,
    privateAdult := true, mitigated := false }

/-- Someone shouts in an inner room that nobody hears in the street: under čl. 10 only. -/
def insideOnly : Case :=
  { place := .flat, exposed := false, act := .shouting, needless := true, citizensUpset := false, tenantsUpset := true,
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

/-- The witness in words: shouting at night on a balcony above the street, without need and without mitigating circumstances. The balcony is exposed
to sight and hearing and order is disturbed, so it is a public place (čl. 2) and the fine is exactly 50 KM (čl. 9); it is also part of a flat, and the
noise upsets citizens and tenants, so the fine is at least 300 KM (čl. 10). Shouting in the street falls under čl. 9 only, shouting heard only inside
the building under čl. 10 only: the conditions cross. -/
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

/-- `publicItem` on the definition's sentence about flats alone, and on shouting alone. -/
def publicItemOnFlats : Norm Case Nat :=
  { publicItem with scope := fun s => publicItem.scope s ∧ s.place = .flat ∧ s.act = .shouting }

/-- Reading B. Every shout in an exposed part of a flat that disturbs order is needless noise in a flat, and not the reverse: compared so, čl. 9
is the special rule and its 50 KM prevail. -/
theorem settled_if_sentence_on_flats_compared_alone : Settled publicItemOnFlats flatItem :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.1.2.1, h.2.1, Or.inl h.2.2, Or.inl h.1.2.2.1⟩, insideOnly, by simp [flatItem, insideOnly], by simp [publicItemOnFlats, publicItem, insideOnly]⟩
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
    deontic := .duty fun _ f => f .inPublic = 50 }

def flatItemIfTwo : Norm Case Fixing :=
  { source := flatItem.source, scope := flatItem.scope, exceptions := flatItem.exceptions
    deontic := .duty fun _ f => 300 ≤ f .inFlat ∧ f .inFlat ≤ 600 }

/-- Each item bounding the fine for its own misdemeanour only: a pair of fines keeps both. -/
theorem no_collision_if_two (s : Case) : ¬ Collide publicItemIfTwo flatItemIfTwo s := by
  intro ⟨_, _, h⟩
  exact h (fun o => match o with | .inPublic => 50 | .inFlat => 300) ⟨rfl, ⟨by decide, by decide⟩⟩

end BihLaw.Findings.Bih2900
