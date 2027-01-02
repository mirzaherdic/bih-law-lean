import BihLaw.Defeasible

/-!
# BIH-4371, second formalization (MH-3964)

Written from the claim and the articles alone.

The social protection law of Srednjobosanski kanton gives the permanent money allowance (stalna novčana pomoć) to whoever is
unable to work, has no means and has no relative who can support them. It counts a woman older than 60 and a man older than 65
as unable to work. The state law forbids different treatment because of sex in social protection. The situation holds the facts
that a woman and a man share; the conduct is what the centre for social work decides on each claim. Refusing both is among the
conducts too: it breaches the cantonal law towards the woman.
-/

namespace BihLaw.Findings.Bih4371CrossCheck

inductive Sex where
  | woman
  | man
  deriving Repr, DecidableEq

/-- Two claimants, a woman and a man, whose facts are the same. Pregnancy and childbirth (čl. 27 tač. 3) are left out of the type:
they are no fact the two could share. -/
structure Situation where
  /-- Residence in the Canton (čl. 165) and "nosioci porodice" (čl. 26 st. 2). -/
  residentHead : Bool
  /-- A conviction of čl. 8, the same right on another ground (čl. 9), property or a gift of property (čl. 173 st. 1, 2), or another
  form of social protection that čl. 26 st. 3 does not allow beside the allowance. -/
  barred : Bool
  /-- Completed years of life. -/
  years : Nat
  /-- Days since the last birthday. -/
  days : Nat
  /-- A ground of čl. 27 that does not look at sex: tač. 1 (incapacity, 70 %), 4 (care of a child under one), 5 (a child),
  6 (lasting impairments), 7 (care of a person with a disability). -/
  otherGround : Bool
  /-- Čl. 26 st. 1 tač. 2 with čl. 30: no income or property, or not enough to live on. -/
  noMeans : Bool
  /-- Čl. 26 st. 1 tač. 3 with čl. 32: no relative bound to support them, or none who can. -/
  noSupport : Bool
  deriving Repr, DecidableEq

/-- What the centre decides on the claim of each: `true` grants the allowance. -/
structure Conduct where
  grants : Sex → Bool

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
    article := "čl. 26 st. 1; čl. 27 tač. 2" }

def banSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 1 and 2; čl. 6 tač. c" }

/-- Čl. 27 tač. 2: "žena starija od 60 godina i muškarac stariji od 65 godina". -/
def ageLimit : Sex → Nat
  | .woman => 60
  | .man => 65

/-- "starija od": past the birthday itself. -/
def OlderThan (s : Situation) (n : Nat) : Prop :=
  n < s.years ∨ (s.years = n ∧ 0 < s.days)

/-- Čl. 27: "Nesposobnima za rad, odnosno spriječenima u ostvarivanju prava na rad … smatraju se: …". -/
def DeemedUnable (s : Situation) (x : Sex) : Prop :=
  OlderThan s (ageLimit x) ∨ s.otherGround = true

/-- All conditions of čl. 26 st. 1 and nothing that bars the right. -/
def Entitled (s : Situation) (x : Sex) : Prop :=
  s.barred = false ∧ DeemedUnable s x ∧ s.noMeans = true ∧ s.noSupport = true

/-- Čl. 26 st. 1: "Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice pod sljedećim uvjetima"; čl. 33 st. 1: the
allowance "pripada pojedincu i porodici ako ispunjavaju uvjete iz članova 26. i 30.". Čl. 184 fines the director of a centre that
withholds a right (al. 4) and one that "omogući korištenje prava licu kojem ne pripada pravo na osnovu ovoga zakona" (al. 5). So the
centre grants the claim exactly where the conditions hold. The law has no clause that gives way to another law. -/
def canton : Norm Situation Conduct :=
  { source := cantonSource
    scope := fun s => s.residentHead = true
    deontic := .duty fun s c => ∀ x, c.grants x = true ↔ Entitled s x }

/-- Čl. 5, first sentence: "Zakonske mjere i radnje neće se smatrati diskriminacijskim kada se svode na nepovoljno razlikovanje
ili različito postupanje ako su zasnovane na objektivnoj i razumnoj opravdanosti." -/
def justified : OpenTerm Situation :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := { banSource with article := "čl. 5" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether the reasons for two ages are objective and reasonable is a judgment on the aims of the law and on facts outside it" }

/-- Čl. 5, second sentence, on the measures of tač. a to h: "kada se njima ostvaruje legitiman cilj i ako postoji razuman odnos
proporcionalnosti". Tač. a ("privremenih posebnih mjera", among others for "žene", "starija lica") is the one that could cover the
lower age; tač. d is on the age for ending employment and for retirement, and this allowance is no pension. -/
def specialMeasure : OpenTerm Situation :=
  { term := "ostvaruje legitiman cilj i ako postoji razuman odnos proporcionalnosti"
    source := { banSource with article := "čl. 5 tač. a, d" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether an age limit without an end date is a listed measure, serves a legitimate aim and is in proportion to it is a judgment" }

def article5 : Exception Situation :=
  { source := { banSource with article := "čl. 5" }, holds := fun s => justified.Holds s ∨ specialMeasure.Holds s }

/-- Čl. 2 st. 1: "svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … na osnovu …
spola"; čl. 3 st. 1: a less favourable position than another's "u sličnim situacijama", here the same facts; čl. 2 st. 2: the ban
binds "sve javne organe … u svim oblastima, a naročito: … socijalne zaštite"; čl. 6: "svih javnih tijela na nivou države, entiteta,
kantona", tač. c: "socijalne naknade, socijalnu pomoć". The priority clause of čl. 24 st. 1 holds only "u postupcima po ovom zakonu"
and is left out; between two legal orders `overrides` would have no effect. -/
def ban : Norm Situation Conduct :=
  { source := banSource
    enacted := 20090805
    scope := fun _ => True
    exceptions := [article5]
    deontic := .duty fun _ c => c.grants .man = c.grants .woman }

/-- Both are 62, without income, property or relatives who can support them, and have no other ground. -/
def witness : Situation :=
  { residentHead := true, barred := false, years := 62, days := 0, otherGround := false, noMeans := true, noSupport := true }

/-- Where the two norms clash: older than 60, not older than 65, in need, with no other ground. -/
def Gap (s : Situation) : Prop :=
  s.barred = false ∧ OlderThan s 60 ∧ ¬ OlderThan s 65 ∧ s.otherGround = false ∧ s.noMeans = true ∧ s.noSupport = true

theorem woman_entitled {s : Situation} (h : Gap s) : Entitled s .woman :=
  ⟨h.1, Or.inl h.2.1, h.2.2.2.2.1, h.2.2.2.2.2⟩

theorem man_not_entitled {s : Situation} (h : Gap s) : ¬ Entitled s .man := by
  intro e
  cases e.2.1 with
  | inl ha => exact h.2.2.1 ha
  | inr ho => rw [h.2.2.2.1] at ho; cases ho

/-- The collision in every situation of the gap, if a court finds neither ground of čl. 5. -/
theorem genuine_in_gap (s : Situation) (hr : s.residentHead = true) (hg : Gap s)
    (hj : ¬ justified.Holds s) (hm : ¬ specialMeasure.Holds s) : GenuineConflictAt canton ban s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hr, ⟨trivial, ?_⟩, ?_⟩,
    unsettled_of_order_ne (show Jurisdiction.canton "Srednjobosanski" ≠ .state by decide) id id⟩
  · intro e he
    cases he with
    | head => exact fun h => h.elim hj hm
    | tail _ h' => cases h'
  · intro c hc
    have hw : c.grants .woman = true := (hc.1 .woman).2 (woman_entitled hg)
    have he : c.grants .man = c.grants .woman := hc.2
    exact man_not_entitled hg ((hc.1 .man).1 (he.trans hw))

theorem witness_in_gap : Gap witness :=
  ⟨rfl, Or.inl (by decide), by unfold OlderThan; decide, rfl, rfl, rfl⟩

/-- **BIH-4371**, if a court finds that čl. 5 does not justify the difference. A woman and a man, both 62 and equally without means,
claim the permanent allowance. The cantonal law gives it to her and refuses it to him; the state law wants one answer for both. -/
theorem conflict (hj : ¬ justified.Holds witness) (hm : ¬ specialMeasure.Holds witness) : GenuineConflict canton ban :=
  ⟨witness, genuine_in_gap witness rfl witness_in_gap hj hm⟩

/-- Control: if a court finds either ground of čl. 5, nothing collides in that situation. -/
theorem no_collision_if_justified (s : Situation) (h : justified.Holds s ∨ specialMeasure.Holds s) :
    ¬ GenuineConflictAt canton ban s :=
  not_genuine_of_defeated (Or.inr ⟨article5, List.mem_singleton.mpr rfl, h⟩)

/-- Control: where the cantonal law treats both alike nothing collides. -/
theorem no_collision_of_same_right (s : Situation) (h : Entitled s .woman ↔ Entitled s .man) :
    ¬ GenuineConflictAt canton ban s := by
  intro hg
  by_cases hw : Entitled s .woman
  · refine hg.1.2.2 ⟨fun _ => true⟩ ⟨?_, rfl⟩
    intro x
    cases x with
    | woman => exact ⟨fun _ => hw, fun _ => rfl⟩
    | man => exact ⟨fun _ => h.1 hw, fun _ => rfl⟩
  · refine hg.1.2.2 ⟨fun _ => false⟩ ⟨?_, rfl⟩
    intro x
    cases x with
    | woman => exact ⟨fun h' => (by cases h'), fun h' => absurd h' hw⟩
    | man => exact ⟨fun h' => (by cases h'), fun h' => absurd (h.2 h') hw⟩

/-- So the clash is limited to the gap: with another ground both have the right, whatever their age. -/
theorem same_right_with_other_ground (s : Situation) (h : s.otherGround = true) :
    Entitled s .woman ↔ Entitled s .man :=
  ⟨fun e => ⟨e.1, Or.inr h, e.2.2⟩, fun e => ⟨e.1, Or.inr h, e.2.2⟩⟩

/-- Control: if the cantonal law only gave rights and did not order a refusal, granting both would honour both laws. The reading is not
taken because of čl. 184 al. 5. -/
theorem no_collision_if_only_a_right (s : Situation) :
    ∃ c : Conduct, (∀ x, Entitled s x → c.grants x = true) ∧ c.grants .man = c.grants .woman :=
  ⟨⟨fun _ => true⟩, fun _ _ => rfl, rfl⟩

end BihLaw.Findings.Bih4371CrossCheck
