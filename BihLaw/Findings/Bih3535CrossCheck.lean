import BihLaw.Patterns.Numeric

/-!
# BIH-3535, second formalization (cross-check, MH-2547)

RS Krivični zakonik čl. 139 st. 3 with st. 1 (an official who denies a right on a ground of difference: six months to five
years) against čl. 140 st. 2 with st. 1 (an official who denies the use of a language or script: a fine or up to two years).
Written from the articles alone.
-/

namespace BihLaw.Findings.Bih3535CrossCheck

/-- The code as consolidated in `corpus/rs/krivicni-zakonik-republike-srpske`. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := article }

/-- The principal penalty the court imposes for the act, sentenced as one offence. Čl. 52 st. 1: 'Sud će učiniocu krivičnog
djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Čl. 44 st. 4: only one principal penalty.
Mitigation (čl. 53, 54) only goes below the range, so it plays no part in a clash at the upper limit. -/
inductive Penalty where
  | fine
  | prison (months : Nat)

structure Case where
  /-- čl. 123 st. 1 tač. 3 -/
  official : Bool
  /-- 'zloupotrebom službenog položaja ili ovlaštenja', the same words in both articles -/
  abuseOfOffice : Bool
  /-- 'uskrati ili ograniči' -/
  deniesOrRestricts : Bool
  /-- čl. 139 st. 1 'slobodu ili pravo čovjeka utvrđeno ustavom, zakonom ili ratifikovanim međunarodnim ugovorom' -/
  guaranteedRight : Bool
  /-- The right is that of using a language or script (čl. 140 st. 1). -/
  languageOrScript : Bool
  /-- čl. 140 st. 1 'građanima' -/
  citizens : Bool
  /-- čl. 139 st. 1 'na osnovu razlike u … jeziku, … nacionalnoj ili etničkoj pripadnosti, … ili nekom drugom ličnom svojstvu' -/
  onGroundOfDifference : Bool
  /-- čl. 139 st. 1, second alternative: 'na osnovu ove razlike daje građanima povlastice ili pogodnosti suprotno …' -/
  unlawfulPrivileges : Bool
  /-- čl. 139 st. 2: 'vrši proganjanje lica ili organizacija zbog njihovog zalaganja za ravnopravnost ljudi' -/
  persecutesAdvocates : Bool

/-- Čl. 139 st. 3: 'Ako djelo iz st. 1. i 2. ovog člana učini službeno lice zloupotrebom službenog položaja ili ovlaštenja,
kazniće se kaznom zatvora od šest mjeseci do pet godina.' St. 1: 'Ko na osnovu razlike u … uskrati ili ograniči slobodu ili
pravo čovjeka utvrđeno ustavom, zakonom ili ratifikovanim međunarodnim ugovorom, ili ko na osnovu ove razlike daje građanima
povlastice ili pogodnosti …'. -/
def discrimination : Norm Case Penalty :=
  { source := kz "čl. 139 st. 3"
    scope := fun s => s.official = true ∧ s.abuseOfOffice = true ∧
      ((s.onGroundOfDifference = true ∧
          ((s.deniesOrRestricts = true ∧ s.guaranteedRight = true) ∨ s.unlawfulPrivileges = true)) ∨
        s.persecutesAdvocates = true)
    deontic := .permission fun _ c => ∃ m, c = .prison m ∧ 6 ≤ m ∧ m ≤ 60 }

/-- Čl. 140 st. 2: 'Ako djelo iz stava 1. ovog člana izvrši službeno lice zloupotrebom službenog položaja ili ovlaštenja, kazniće
se novčanom kaznom ili kaznom zatvora do dvije godine.' St. 1: 'Ko uskrati ili ograniči građanima pravo na upotrebu jezika ili
pisma zagarantovanog ustavom, zakonom ili ratifikovanim međunarodnim ugovorom'. No ground is asked for. -/
def language : Norm Case Penalty :=
  { source := kz "čl. 140 st. 2"
    scope := fun s => s.official = true ∧ s.abuseOfOffice = true ∧ s.deniesOrRestricts = true ∧
      s.guaranteedRight = true ∧ s.languageOrScript = true ∧ s.citizens = true
    deontic := .duty fun _ c => c = .fine ∨ ∃ m, c = .prison m ∧ m ≤ 24 }

/-- An official abuses their powers and refuses citizens the guaranteed use of their language because of their nationality. -/
def witness : Case :=
  { official := true, abuseOfOffice := true, deniesOrRestricts := true, guaranteedRight := true, languageOrScript := true,
    citizens := true, onGroundOfDifference := true, unlawfulPrivileges := false, persecutesAdvocates := false }

/-- Čl. 139 st. 3 allows three years of prison, čl. 140 st. 2 at most two. The conditions cross: čl. 139 covers other
rights, čl. 140 a refusal for any reason (to save work, say), so neither is the narrower rule. -/
theorem conflict : GenuineConflict discrimination language := by
  refine Patterns.genuine_of_one_act (s := witness)
    (t₁ := { witness with languageOrScript := false }) (t₂ := { witness with onGroundOfDifference := false })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
      .prison 36, ⟨36, rfl, by decide, by decide⟩, ?_⟩
    rfl ⟨rfl, rfl, Or.inl ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩⟩ ?_ ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    rcases h with h | ⟨m, hm, hle⟩
    · cases h
    · cases hm; exact absurd hle (by decide)
  · intro hs; exact absurd hs.2.2.2.2.1 (by decide)
  · intro hs; exact absurd hs.2.2 (by decide)

end BihLaw.Findings.Bih3535CrossCheck
