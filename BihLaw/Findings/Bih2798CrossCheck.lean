import BihLaw.Defeasible

/-!
# BIH-2798, cross-check (MH-2767)

Second formalization, made from the claim and the articles alone.

Unsko-sanski kanton: a child under 14 takes part in a fight in public because the parent failed to supervise it. The
cantonal law fines the parent for the neglect with 300 to 700 KM; the federal Zakon o prekršajima has the parent punished
as if they had committed the child's misdemeanour, for which the same cantonal law lays down 500 to 1.200 KM. The ranges
overlap (500 to 700 KM), so the two duties can be kept together; what collides is the choice each range gives the court.
-/

namespace BihLaw.Findings.Bih2798CrossCheck

open BihLaw

/-- Who is to be punished: both articles name the same three persons. -/
inductive Person where
  | parent
  | adopter
  | guardian
  | other
  deriving DecidableEq, Repr

/-- Where the child acted: a public place (čl. 3 st. 1); a place visible from one, or an act whose consequence came about
there (st. 2); a common room of a residential building open to others (st. 3). -/
inductive Place where
  | publicPlace
  | visibleOrConsequence
  | commonRoom
  | elsewhere
  deriving DecidableEq, Repr

/-- One act of a child and the omission of the person answering for the child, in the canton, under both laws in force. -/
structure Case where
  person : Person
  /-- The child's age in completed years at the time of the act. -/
  age : Nat
  place : Place
  /-- čl. 6 tač. d: 'aktivno sudjeluje u tuči na bilo koji način' -/
  fights : Bool
  /-- čl. 6 tač. d: the act has the features of the offence of čl. 174 of the FBiH Krivični zakon. -/
  crimeOfCl174 : Bool
  /-- 'narušava javni red i mir' -/
  disturbsPeace : Bool
  /-- The child committed some other misdemeanour of the cantonal law. -/
  otherOffence : Bool
  /-- The act is the consequence of the person's failure to give the care (supervision) that was due. -/
  fromNeglect : Bool
  /-- The person was able to supervise. -/
  couldSupervise : Bool
  /-- Zakon o prekršajima čl. 19: no graver consequences, and mitigating circumstances that let the court go below the range. -/
  mitigation : Bool
  /-- Zakon o prekršajima čl. 27: a plainly light form, with circumstances that greatly reduce the liability. -/
  reprimandGrounds : Bool

/-- What the court does with the person found liable (čl. 21 st. 1): a fine in KM, a conditional sentence with the fine
it determines (čl. 25), or a reprimand (čl. 27). -/
inductive Sanction where
  | fine (km : Nat)
  | conditional (km : Nat)
  | reprimand

/-- The sanction keeps to a fine of `lo` to `hi` KM, read with čl. 19 (below the range, never below the 30 KM of čl. 22
st. 4) and čl. 27. -/
def Within (lo hi : Nat) (c : Case) : Sanction → Prop
  | .fine n | .conditional n => (lo ≤ n ∧ n ≤ hi) ∨ (c.mitigation = true ∧ 30 ≤ n ∧ n < lo)
  | .reprimand => c.reprimandGrounds = true

/-- Item 2 of čl. 7 st. 1: "Ko na javnom mjestu narušava javni red i mir učestvovanjem u tuči, …", with the definition of
taking part in a fight in čl. 6 tač. d ("… a ne čini obilježje bića krivičnog djela iz člana 174. Krivičnog zakona …") and
the places of čl. 3. -/
def ClaimedOffence (c : Case) : Prop :=
  c.place ≠ .elsewhere ∧ c.fights = true ∧ c.crimeOfCl174 = false ∧ c.disturbsPeace = true

/-- The person, the omission and the ability to supervise, worded alike in both laws. -/
def Neglect (c : Case) : Prop :=
  c.person ≠ .other ∧ c.fromNeglect = true ∧ c.couldSupervise = true

def cantonSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/10", article := "čl. 7 st. 1 tač. 37; čl. 12 st. 3" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 40 st. 7; čl. 113 st. 2" }

/-- Zakon o javnom redu i miru (USK) čl. 7 st. 1 tač. 37: "Roditelj, usvojitelj ili staratelj maloljetnika koji je učinio
prekršaj protiv javnog reda i mira propisan ovim zakonom, ako je izvršenje prekršaja posljedica njihovog propuštanja
dužnog staranja o maloljetniku, a u mogućnosti su da takav nadzor vrše"; čl. 12 st. 3: "… 37. i 38. novčanom kaznom od 300
do 700 KM". Here as the limit it puts on the court. -/
def cantonal : Norm Case Sanction where
  source := cantonSource
  scope c := Neglect c ∧ c.age < 18 ∧ (ClaimedOffence c ∨ c.otherOffence = true)
  deontic := .duty (Within 300 700)

/-- Zakon o prekršajima čl. 40 st. 7: "Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog
propuštanja dužnog nadzora roditelja, usvojitelja, odnosno staratelja, a ove osobe su bile u mogućnosti da takav nadzor
vrše, roditelj, usvojitelj ili staratelj maloljetnika bit će kažnjen za prekršaj kao da ga je sam učinio." The article
has no amount: whoever does the claimed act is fined under čl. 12 st. 5 of the cantonal law (item 2), 500 to 1.200 KM. The norm is written for that offence of the child.

Čl. 113 st. 2 ("U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon")
is `overrides`. Across legal orders it names the norm to apply and does not settle the pair. -/
def federal : Norm Case Sanction where
  source := federalSource
  scope c := Neglect c ∧ c.age < 14 ∧ ClaimedOffence c
  overrides src := src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
  deontic := .duty (Within 500 1200)

/-- The same rule as the choice it gives the court: within the range any amount may be set, by the circumstances of the
case (Zakon o prekršajima čl. 22 st. 3). -/
def cantonalChoice : Norm Case Sanction :=
  { cantonal with deontic := .permission (Within 300 700) }

/-- The federal rule as a choice within its range. -/
def federalChoice : Norm Case Sanction :=
  { federal with deontic := .permission (Within 500 1200) }

/-- A parent's child of 12 takes active part in a fight in the street and disturbs the peace, without the features of the
criminal offence, because the parent, who could have, did not supervise it. No mitigating circumstances and no grounds
for a reprimand. -/
def witness : Case :=
  { person := .parent, age := 12, place := .publicPlace, fights := true, crimeOfCl174 := false, disturbsPeace := true,
    otherOffence := false, fromNeglect := true, couldSupervise := true, mitigation := false, reprimandGrounds := false }

theorem cantonal_applies : cantonal.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [cantonal, Neglect, ClaimedOffence, witness])

theorem federal_applies : federal.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [federal, Neglect, ClaimedOffence, witness])

/-- **The conflict.** In the witness case both articles fine the parent. The cantonal rule lets the court set 400 KM; the
federal one, through the fine for the child's misdemeanour, forbids anything under 500 KM. The laws belong to two legal
orders, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cantonalChoice federal := by
  refine ⟨witness, ⟨cantonal_applies, federal_applies, .fine 400, ?_, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Or.inl (by decide)
  · simp [Within, witness]

/-- The other end: the federal rule lets the court set 1.000 KM, which the cantonal range forbids. -/
theorem conflict_above : GenuineConflict federalChoice cantonal := by
  refine ⟨witness, ⟨federal_applies, cantonal_applies, .fine 1000, ?_, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Or.inl (by decide)
  · simp [Within, witness]

/-! ## Controls -/

/-- If the cantonal 'maloljetnik' meant only those from 14 to 18 (as in čl. 40 st. 8), no case would be under both. The
words do not say so: the federal law itself calls a child under 14 'maloljetnik' (čl. 40 st. 2 and 7),
and item 35 of the cantonal law speaks of 'maloljetnika mlađeg od 16 godina' without a lower limit. -/
theorem no_common_case_if_minor_from_14 (c : Case) :
    ¬ ((cantonal.scope c ∧ 14 ≤ c.age) ∧ federal.scope c) := by
  intro ⟨⟨_, h⟩, _, h', _⟩
  exact absurd h' (Nat.not_lt.mpr h)

/-- If the neglect and the child's act were two misdemeanours, each fine would keep to its own range (čl. 24 st. 1) and
nothing would collide. Not adopted: the person, the omission and its consequence are the same in both articles, and
st. 7 sends to the fine of the canton's own law. An inference. -/
theorem no_collision_if_two (c : Case) :
    ∃ neglect offence : Sanction, Within 300 700 c neglect ∧ Within 500 1200 c offence :=
  ⟨.fine 300, .fine 500, Or.inl (by decide), Or.inl (by decide)⟩

/-- If st. 7 said only that the person is liable and left the amount to the canton's rule for parents, every sanction
within the cantonal range would meet both. Not adopted: 'kao da ga je sam učinio' equates the person with the offender
of the child's misdemeanour, for which the canton lays down a fine of its own. An inference. -/
theorem no_collision_if_liability_only :
    ¬ ∃ c, Collide cantonal { federal with deontic := .duty fun _ _ => True } c := by
  intro ⟨c, _, _, h⟩
  exact h (.fine 300) ⟨Or.inl (by decide), trivial⟩

/-- Read as two duties only, the ranges never clash: 600 KM meets both. -/
theorem no_duty_clash (c : Case) : ¬ Deontic.Clash cantonal.deontic federal.deontic c :=
  fun h => h (.fine 600) ⟨Or.inl (by decide), Or.inl (by decide)⟩

end BihLaw.Findings.Bih2798CrossCheck
