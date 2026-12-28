import BihLaw.Defeasible

/-!
# BIH-3659, cross-check (MH-2725)

Second formalization, made from the claim and the articles alone. Krivični zakon Brčko distrikta BiH: whoever
breaks the protection of a computer system and so reaches the data in it is punished under čl. 387 st. 2 (a fine or up
to three years) and under čl. 391 st. 1 (a fine or up to one year).

One act on one object with one harm, the security of a protected system, described twice in one chapter (XXXII).
Neither description is the narrower one, and the code has no clause between them.
-/

namespace BihLaw.Findings.Bih3659CrossCheck

/-- What a person did to a computer system, in the terms of the two articles. -/
structure Act where
  /-- čl. 12 st. 1: done on the territory of Brčko District. -/
  inDistrict : Bool
  /-- The person is guilty and acted with intent. -/
  guilty : Bool
  /-- 'neovlašteno', a condition of both articles. -/
  unauthorised : Bool
  /-- čl. 387 st. 2: 'pristupi računarskim podacima ili programima'. -/
  accessesData : Bool
  /-- čl. 387 st. 2: 'unatoč zaštitnim mjerama'. -/
  despiteMeasures : Bool
  /-- čl. 387 st. 2: 'neovlašteno presreće njihov prenos'. -/
  interceptsTransfer : Bool
  /-- čl. 391 st. 1: 'se … uključi u sistem ili mrežu elektroničke obrade podataka'. -/
  connects : Bool
  /-- čl. 391 st. 1: 'kršenjem mjera zaštite'. -/
  breaksMeasures : Bool
  /-- čl. 387 st. 3: a system, datum or program of a public body or company of special public interest, or
  'znatna šteta'. -/
  publicBodyOrMajorDamage : Bool
  /-- čl. 391 st. 2: 'upotrijebi podatak dobijen na način iz stava 1'. -/
  usesData : Bool
  deriving DecidableEq

/-- The main penalty for the act (čl. 41 st. 4: only one may be imposed as the main one). -/
inductive Penalty where
  | fine
  | prison (months : Nat)
  deriving DecidableEq

/-- 'novčanom kaznom ili kaznom zatvora do …'; the least prison is thirty days (čl. 43 st. 1), here one month. -/
def fineOrPrisonUpTo (max : Nat) : Penalty → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ max

def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article := article }

/-- Čl. 387 st. 2: 'Ko unatoč zaštitnim mjerama neovlašteno pristupi računarskim podacima ili programima ili
neovlašteno presreće njihov prenos'. The second limb has its own 'neovlašteno' and does not ask for measures. -/
def dataAccess (s : Act) : Prop :=
  s.inDistrict = true ∧ s.guilty = true ∧ s.unauthorised = true ∧
    ((s.despiteMeasures = true ∧ s.accessesData = true) ∨ s.interceptsTransfer = true)

/-- Čl. 391 st. 1: 'Ko se neovlašteno uključi u sistem ili mrežu elektroničke obrade podataka kršenjem mjera
zaštite'. -/
def systemAccess (s : Act) : Prop :=
  s.inDistrict = true ∧ s.guilty = true ∧ s.unauthorised = true ∧ s.connects = true ∧ s.breaksMeasures = true

/-- Čl. 387 st. 2 with čl. 49 st. 1 (the court sets the penalty within the limits laid down for the offence): the court
may impose 'novčanom kaznom ili kaznom zatvora do tri godine'. St. 3 has its own penalty for the graver form. -/
def art387 : Norm Act Penalty :=
  { source := kz "čl. 387 st. 2"
    scope := dataAccess
    exceptions := [{ source := kz "čl. 387 st. 3", holds := fun s => s.publicBodyOrMajorDamage = true }]
    deontic := .permission fun _ p => fineOrPrisonUpTo 36 p }

/-- Čl. 391 st. 1 with čl. 49 st. 1: the penalty must be 'novčanom kaznom ili kaznom zatvora do jedne godine'. St. 2 has
its own penalty for whoever uses the data. -/
def art391 : Norm Act Penalty :=
  { source := kz "čl. 391 st. 1"
    scope := systemAccess
    exceptions := [{ source := kz "čl. 391 st. 2", holds := fun s => s.usesData = true }]
    deontic := .duty fun _ p => fineOrPrisonUpTo 12 p }

/-- With intent and without authority someone breaks the password of a private firm's system, connects to it and opens
the files there. No public body, no great damage, and the data are not used. -/
def witness : Act :=
  { inDistrict := true, guilty := true, unauthorised := true, accessesData := true, despiteMeasures := true
    interceptsTransfer := false, connects := true, breaksMeasures := true, publicBodyOrMajorDamage := false
    usesData := false }

/-- Data in transfer are intercepted without connecting to the system: only čl. 387 st. 2. -/
def interception : Act :=
  { witness with accessesData := false, despiteMeasures := false, interceptsTransfer := true, connects := false
                 breaksMeasures := false }

/-- The protection of a network is broken and the person connects, but opens no datum or program: only čl. 391 st. 1.
Čl. 391 st. 2 ('podatak dobijen na način iz stava 1') itself treats obtaining data as something further. -/
def connectionOnly : Act := { witness with accessesData := false }

theorem collide : Collide art387 art391 witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩, .prison 24, ?_, ?_⟩
  · intro e he; simp [art387] at he; subst he; simp [witness]
  · intro e he; simp [art391] at he; subst he; simp [witness]
  · show 1 ≤ 24 ∧ 24 ≤ 36; omega
  · show ¬ (1 ≤ 24 ∧ 24 ≤ 12); omega

/-- In `witness` čl. 387 st. 2 lets the court impose two years of prison; čl. 391 st. 1 forbids more than one. Each
article reaches cases the other does not (`interception`, `connectionOnly`), both stand in one act, and neither gives
way to the other, so no rule decides. -/
theorem conflict : GenuineConflict art387 art391 := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h)
    (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := interception) ⟨rfl, rfl, rfl, Or.inr rfl⟩
      (fun h => absurd h.2.2.2.1 (by decide))
  · refine not_moreSpecific_of (t := connectionOnly) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => ?_)
    rcases h.2.2.2 with h | h
    · exact absurd h.2 (by decide)
    · exact absurd h (by decide)

/-! ## Controls: the readings not taken -/

/-- Čl. 391 st. 1 if every connection to a system also reached its data or programs despite the measures. -/
def art391Reaching : Norm Act Penalty :=
  { art391 with scope := fun s => systemAccess s ∧ s.despiteMeasures = true ∧ s.accessesData = true }

/-- On that reading čl. 391 st. 1 would be the special rule, and nothing would be left to decide. -/
theorem settled_if_connection_reaches_data : Settled art391Reaching art387 := by
  refine settled_specialis_within_act rfl rfl rfl ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact ⟨fun t h => ⟨h.1.1, h.1.2.1, h.1.2.2.1, Or.inl h.2⟩,
      interception, ⟨rfl, rfl, rfl, Or.inr rfl⟩, fun h => absurd h.2.2 (by decide)⟩

/-- If the one act were two offences, čl. 54 st. 1 would have the court set a penalty for each, within its own limits:
some pair of penalties honours both articles. -/
theorem no_collision_if_two_offences :
    ∃ forData forSystem : Penalty, fineOrPrisonUpTo 36 forData ∧ ¬ fineOrPrisonUpTo 12 forData ∧
      fineOrPrisonUpTo 12 forSystem :=
  ⟨.prison 24, .prison 6, by show 1 ≤ 24 ∧ 24 ≤ 36; omega, by show ¬ (1 ≤ 24 ∧ 24 ≤ 12); omega,
    by show 1 ≤ 6 ∧ 6 ≤ 12; omega⟩

end BihLaw.Findings.Bih3659CrossCheck
