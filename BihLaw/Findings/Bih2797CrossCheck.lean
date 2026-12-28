import BihLaw.Defeasible

/-!
# BIH-2797, cross-check (MH-2767)

Second formalization, made from the claim and the articles alone.

Zeničko-dobojski kanton: a child under 14 quarrels loudly in public because the parent failed to supervise it. The
cantonal law fines the parent for the neglect with 100 to 300 KM; the federal Zakon o prekršajima has the parent punished
as if they had committed the child's misdemeanour, for which the same cantonal law lays down 50 KM.
-/

namespace BihLaw.Findings.Bih2797CrossCheck

open BihLaw

/-- Who is to be punished: both articles name the same three persons. -/
inductive Person where
  | parent
  | adopter
  | guardian
  | other
  deriving DecidableEq, Repr

/-- Where the child acted: a public place (čl. 2), or one of the places čl. 4 adds for items 1 to 10 and 14. -/
inductive Place where
  | publicPlace
  | addedByCl4
  | elsewhere
  deriving DecidableEq, Repr

/-- One act of a child and the omission of the person answering for the child, in the canton, under both laws in force. -/
structure Case where
  person : Person
  /-- The child's age in completed years at the time of the act. -/
  age : Nat
  place : Place
  /-- 'svađom, vikom, nepristojnim ili drskim ponašanjem' -/
  quarrel : Bool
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

/-- Item 1 of čl. 3 st. 1: "ko na javnom mjestu narušava javni red i mir svađom, vikom, nepristojnim ili drskim
ponašanjem", with čl. 4 on the places where the offender is punished too. -/
def ClaimedOffence (c : Case) : Prop :=
  (c.place = .publicPlace ∨ c.place = .addedByCl4) ∧ c.quarrel = true ∧ c.disturbsPeace = true

/-- The person, the omission and the ability to supervise, worded alike in both laws. -/
def Neglect (c : Case) : Prop :=
  c.person ≠ .other ∧ c.fromNeglect = true ∧ c.couldSupervise = true

def cantonSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/16 – prečišćeni tekst, 6/17, 10/21", article := "čl. 3 st. 1 tač. 25; čl. 6 st. 1 tač. 3" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 40 st. 7; čl. 113 st. 2" }

/-- Zakon o javnom redu i miru (ZDK) čl. 3 st. 1 tač. 25: "roditelj, usvojilac, odnosno staralac maloljetnika koji je
učinio prekršaj protiv javnog reda i mira propisan ovim zakonom, ako je izvršenje prekršaja posljedica njihovog
propuštanja dužnog staranja o maloljetniku, a u mogućnosti su da takav nadzor vrše"; čl. 6 st. 1 tač. 3: "za prekršaj iz
člana 3. tačka 8., 10., 11., 12., 19., 23., 24., 25 i 26. ovog zakona novčanom kaznom od 100- 300 KM". -/
def cantonal : Norm Case Sanction where
  source := cantonSource
  scope c := Neglect c ∧ c.age < 18 ∧ (ClaimedOffence c ∨ c.otherOffence = true)
  deontic := .duty (Within 100 300)

/-- Zakon o prekršajima čl. 40 st. 7: "Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog
propuštanja dužnog nadzora roditelja, usvojitelja, odnosno staratelja, a ove osobe su bile u mogućnosti da takav nadzor
vrše, roditelj, usvojitelj ili staratelj maloljetnika bit će kažnjen za prekršaj kao da ga je sam učinio." The article
has no amount: whoever does the claimed act is fined under čl. 6 st. 1 tač. 4 of the cantonal law (item 1), 50 KM. The norm is written for that offence of the child.

Čl. 113 st. 2 ("U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon")
is `overrides`. Across legal orders it names the norm to apply and does not settle the pair. -/
def federal : Norm Case Sanction where
  source := federalSource
  scope c := Neglect c ∧ c.age < 14 ∧ ClaimedOffence c
  overrides src := src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
  deontic := .duty (Within 50 50)

/-- A parent's child of 12 disturbs the peace in the street by shouting and quarrelling, because the parent, who could
have, did not supervise it. No mitigating circumstances and no grounds for a reprimand. -/
def witness : Case :=
  { person := .parent, age := 12, place := .publicPlace, quarrel := true, disturbsPeace := true, otherOffence := false,
    fromNeglect := true, couldSupervise := true, mitigation := false, reprimandGrounds := false }

theorem cantonal_applies : cantonal.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [cantonal, Neglect, ClaimedOffence, witness])

theorem federal_applies : federal.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [federal, Neglect, ClaimedOffence, witness])

theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **The conflict.** In the witness case both articles fine the parent. The cantonal rule needs at least 100 KM, the
federal one exactly the 50 KM of the child's misdemeanour; a conditional sentence determines the same amounts, and a
reprimand has no grounds. The laws belong to two legal orders, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨cantonal_applies, federal_applies, ?_⟩, unsettled⟩
  intro s ⟨h, h'⟩
  cases s <;> simp [Within, witness] at h h' <;> omega

/-! ## Controls -/

/-- If the cantonal 'maloljetnik' meant only those from 14 to 18 (as in čl. 40 st. 8), no case would be under both. The
words do not say so: the federal law itself calls a child under 14 'maloljetnik' (čl. 40 st. 2 and 7). -/
theorem no_common_case_if_minor_from_14 (c : Case) :
    ¬ ((cantonal.scope c ∧ 14 ≤ c.age) ∧ federal.scope c) := by
  intro ⟨⟨_, h⟩, _, h', _⟩
  exact absurd h' (Nat.not_lt.mpr h)

/-- If the neglect and the child's act were two misdemeanours, each fine would keep to its own range (čl. 24 st. 1) and
nothing would collide. Not adopted: the person, the omission and its consequence are the same in both articles, and
st. 7 sends to the fine of the canton's own law. An inference. -/
theorem no_collision_if_two (c : Case) :
    ∃ neglect offence : Sanction, Within 100 300 c neglect ∧ Within 50 50 c offence :=
  ⟨.fine 100, .fine 50, Or.inl (by decide), Or.inl (by decide)⟩

/-- If st. 7 said only that the person is liable and left the amount to the canton's rule for parents, every sanction
within the cantonal range would meet both. Not adopted: 'kao da ga je sam učinio' equates the person with the offender
of the child's misdemeanour, for which the canton lays down a fine of its own. An inference. -/
theorem no_collision_if_liability_only :
    ¬ ∃ c, Collide cantonal { federal with deontic := .duty fun _ _ => True } c := by
  intro ⟨c, _, _, h⟩
  exact h (.fine 100) ⟨Or.inl (by decide), trivial⟩

/-- With grounds for mitigation (čl. 19) a fine of 50 KM meets both, so the witness has none. -/
theorem no_clash_if_mitigated (c : Case) (h : c.mitigation = true) :
    ¬ Deontic.Clash cantonal.deontic federal.deontic c :=
  fun hc => hc (.fine 50) ⟨Or.inr ⟨h, by decide, by decide⟩, Or.inl (by decide)⟩

end BihLaw.Findings.Bih2797CrossCheck
