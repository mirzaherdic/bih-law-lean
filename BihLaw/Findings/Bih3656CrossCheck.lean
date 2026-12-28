import BihLaw.Defeasible

/-!
# BIH-3656, cross-check (MH-2726)

A creditor who takes money to vote for a decision that harms another creditor in the bankruptcy: prison from six
months to five years (čl. 237a st. 1), or a fine or at most one year (čl. 239 st. 2). The same for the trustee (čl. 237a
st. 2) and the giver (čl. 237a st. 3, čl. 239 st. 3).
-/

namespace BihLaw.Findings.Bih3656CrossCheck

/-- A provision of the Krivični zakon Brčko distrikta Bosne i Hercegovine. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article := article }

/-- The principal sentence for one offence: a fine, or prison in months. Čl. 41 st. 4: 'Ako je za jedno krivično
djelo propisano više kazni, samo se jedna može izreći kao glavna'. -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison between two limits. Čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su
zakonom propisane za to krivično djelo'. Čl. 43 st. 1: prison is never under 30 days (one month here) or over 20
years, which fills in a limit the article leaves out. Mitigation (čl. 50, 51) only lowers a sentence, so it does
not touch the ceilings the theorems below rest on. -/
def prisonFrom (lo hi : Nat) : Sentence → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- A fine, or prison up to a limit. -/
def fineOrPrison (hi : Nat) : Sentence → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

inductive Role where
  | creditor
  | committeeMember
  | trustee
  | other
  deriving DecidableEq

/-- A bribe in a bankruptcy. `recipient` is whose conduct is bought; `byGiver` tells whether the giver or the
recipient is on trial. -/
structure Case where
  recipient : Role
  byGiver : Bool
  /-- the recipient asks for it ('zahtijeva'), the giver offers it ('ponudi') -/
  askedOrOffered : Bool
  /-- received, given -/
  handedOver : Bool
  /-- a promise accepted, made -/
  promised : Bool
  /-- 'imovinska korist' (čl. 239); 'mito' (čl. 237a) has no such limit -/
  pecuniary : Bool
  /-- 'da bi se donijela ili da se ne bi donijela određena odluka' -/
  forDecision : Bool
  /-- 'radi oštećenja', 'da bi se … oštetio barem jedan povjerilac' -/
  toHarmCreditor : Bool
  /-- čl. 237a: 'da bi glasao na određeni način ili propustio glasanje ili na drugi način postupio' -/
  forOwnConduct : Bool

/-- What čl. 237a st. 1 describes beside the person. -/
def Bribe237a (s : Case) : Prop :=
  (s.askedOrOffered = true ∨ s.handedOver = true ∨ s.promised = true) ∧
    s.forOwnConduct = true ∧ s.toHarmCreditor = true

/-- What čl. 239 st. 2 describes beside the person: a benefit received or its promise, for a decision or for harm to a
creditor in another way. As written, the decision need not harm. -/
def Bribe239 (s : Case) : Prop :=
  (s.handedOver = true ∨ s.promised = true) ∧ s.pecuniary = true ∧
    (s.forDecision = true ∨ s.toHarmCreditor = true)

/-- Čl. 237a st. 1: creditor or member of the committee, six months to five years. -/
def art237a1 : Norm Case Sentence :=
  { source := kz "čl. 237a st. 1"
    scope := fun s => s.byGiver = false ∧ (s.recipient = .creditor ∨ s.recipient = .committeeMember) ∧ Bribe237a s
    deontic := .permission fun _ => prisonFrom 6 60 }

/-- Čl. 237a st. 2: the trustee, one to eight years. -/
def art237a2 : Norm Case Sentence :=
  { source := kz "čl. 237a st. 2"
    scope := fun s => s.byGiver = false ∧ s.recipient = .trustee ∧ Bribe237a s
    deontic := .permission fun _ => prisonFrom 12 96 }

/-- Čl. 237a st. 3: the giver, up to three years. -/
def art237a3 : Norm Case Sentence :=
  { source := kz "čl. 237a st. 3"
    scope := fun s => s.byGiver = true ∧ s.recipient ≠ .other ∧ Bribe237a s
    deontic := .permission fun _ => prisonFrom 1 36 }

/-- Čl. 239 st. 2: creditor, member of the committee or trustee, with the penalty of st. 1: 'novčanom kaznom ili kaznom
zatvora do jedne godine'. -/
def art239_2 : Norm Case Sentence :=
  { source := kz "čl. 239 st. 2, st. 1"
    scope := fun s => s.byGiver = false ∧ s.recipient ≠ .other ∧ Bribe239 s
    deontic := .duty fun _ => fineOrPrison 12 }

/-- Čl. 239 st. 3: whoever gives or promises the benefit for the offence of st. 2, the same penalty. -/
def art239_3 : Norm Case Sentence :=
  { source := kz "čl. 239 st. 3, st. 1"
    scope := fun s => s.byGiver = true ∧ s.recipient ≠ .other ∧ Bribe239 s
    deontic := .duty fun _ => fineOrPrison 12 }

/-- A creditor takes 10.000 KM to vote for a decision that harms another creditor. -/
def witness : Case :=
  { recipient := .creditor, byGiver := false, askedOrOffered := false, handedOver := true, promised := false
    pecuniary := true, forDecision := true, toHarmCreditor := true, forOwnConduct := true }

def trusteeWitness : Case := { witness with recipient := .trustee }
def giverWitness : Case := { witness with byGiver := true }

/-- Two years of prison: allowed by čl. 237a st. 1, above the ceiling of čl. 239 st. 2. Čl. 237a alone reaches a mere
demand; čl. 239 alone a benefit for a decision that harms nobody. -/
theorem conflict : GenuineConflict art237a1 art239_2 := by
  refine ⟨witness, ⟨⟨by simp [art237a1, Bribe237a, witness], by simp [art237a1]⟩,
    ⟨by simp [art239_2, Bribe239, witness], by simp [art239_2]⟩,
    .prison 24, by simp [prisonFrom], by simp [fineOrPrison]⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with askedOrOffered := true, handedOver := false })
      (by simp [art237a1, Bribe237a, witness]) (by simp [art239_2, Bribe239, witness]))
    (not_moreSpecific_of (t := { witness with toHarmCreditor := false })
      (by simp [art239_2, Bribe239, witness]) (by simp [art237a1, Bribe237a, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The trustee. -/
theorem conflict_trustee : GenuineConflict art237a2 art239_2 := by
  refine ⟨trusteeWitness, ⟨⟨by simp [art237a2, Bribe237a, trusteeWitness, witness], by simp [art237a2]⟩,
    ⟨by simp [art239_2, Bribe239, trusteeWitness, witness], by simp [art239_2]⟩,
    .prison 24, by simp [prisonFrom], by simp [fineOrPrison]⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { trusteeWitness with askedOrOffered := true, handedOver := false })
      (by simp [art237a2, Bribe237a, trusteeWitness, witness]) (by simp [art239_2, Bribe239, trusteeWitness, witness]))
    (not_moreSpecific_of (t := { trusteeWitness with toHarmCreditor := false })
      (by simp [art239_2, Bribe239, trusteeWitness, witness]) (by simp [art237a2, Bribe237a, trusteeWitness, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The giver. -/
theorem conflict_giver : GenuineConflict art237a3 art239_3 := by
  refine ⟨giverWitness, ⟨⟨by simp [art237a3, Bribe237a, giverWitness, witness], by simp [art237a3]⟩,
    ⟨by simp [art239_3, Bribe239, giverWitness, witness], by simp [art239_3]⟩,
    .prison 24, by simp [prisonFrom], by simp [fineOrPrison]⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { giverWitness with askedOrOffered := true, handedOver := false })
      (by simp [art237a3, Bribe237a, giverWitness, witness]) (by simp [art239_3, Bribe239, giverWitness, witness]))
    (not_moreSpecific_of (t := { giverWitness with toHarmCreditor := false })
      (by simp [art239_3, Bribe239, giverWitness, witness]) (by simp [art237a3, Bribe237a, giverWitness, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls: the readings not taken -/

/-- Čl. 239 st. 2 for one kind of person, if 'ili da bi se na drugi način oštetio' makes the decision one way of
harming a creditor, and whoever takes a benefit for it takes it for conduct of their own. -/
def art239Harm (r : Role) : Norm Case Sentence :=
  { art239_2 with
    scope := fun s => s.byGiver = false ∧ s.recipient = r ∧ Bribe239 s ∧ s.toHarmCreditor = true ∧
      s.forOwnConduct = true }

/-- On that reading, with the persons compared one by one, čl. 239 st. 2 is strictly narrower than čl. 237a st. 1
(which adds the demand and benefits that are not pecuniary), and the milder band prevails. -/
theorem settled_if_decision_must_harm : Settled (art239Harm .creditor) art237a1 := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨?_, { witness with askedOrOffered := true, handedOver := false }, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨hg, hr, hb, hh, ho⟩
    exact ⟨hg, Or.inl hr, Or.inr hb.1, ho, hh⟩
  · simp [art237a1, Bribe237a, witness]
  · simp [art239Harm, Bribe239, witness]

/-- On the same reading with the persons of čl. 239 st. 2 compared as one list, the trustee keeps the conditions
crossing, and the conflict stays. -/
def art239HarmAll : Norm Case Sentence :=
  { art239_2 with
    scope := fun s => s.byGiver = false ∧ s.recipient ≠ .other ∧ Bribe239 s ∧ s.toHarmCreditor = true ∧
      s.forOwnConduct = true }

theorem conflict_if_decision_must_harm_list_whole : GenuineConflict art237a1 art239HarmAll := by
  refine ⟨witness, ⟨⟨by simp [art237a1, Bribe237a, witness], by simp [art237a1]⟩,
    ⟨by simp [art239HarmAll, Bribe239, witness], by simp [art239HarmAll, art239_2]⟩,
    .prison 24, by simp [prisonFrom], by simp [fineOrPrison]⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with askedOrOffered := true, handedOver := false })
      (by simp [art237a1, Bribe237a, witness]) (by simp [art239HarmAll, Bribe239, witness]))
    (not_moreSpecific_of (t := trusteeWitness)
      (by simp [art239HarmAll, Bribe239, trusteeWitness, witness]) (by simp [art237a1, trusteeWitness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom … izvršio više krivičnih djela … sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. `which` says for which of the two the sentence is fixed. -/
def counted (n : Norm Case Sentence) (which : Bool) : Norm (Case × Bool) Sentence :=
  { source := n.source, scope := fun s => n.applies s.1 ∧ s.2 = which
    deontic := match n.deontic with
      | .duty f => .duty fun s => f s.1
      | .permission f => .permission fun s => f s.1 }

/-- Control: if the act were two offences, each band would bound its own sentence and nothing would collide. -/
theorem no_collision_if_two (a b : Norm Case Sentence) (s : Case × Bool) :
    ¬ Collide (counted a true) (counted b false) s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.2 = true := ha.1.2
  have h2 : s.2 = false := hb.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3656CrossCheck
