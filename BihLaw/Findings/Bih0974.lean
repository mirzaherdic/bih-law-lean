import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0974: re-appointment of the director of the UKC Tuzla, 'može biti ponovo imenovan' (TK founder law of the UKC čl. 17 st. 2) vs 'ali najviše za još jedan mandatni period' (FBiH Zakon o zdravstvenoj zaštiti čl. 66 st. 12) — rejected

Canton: Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla (Službene novine
Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02). Federation: Zakon o zdravstvenoj
zaštiti (Službene novine Federacije BiH 46/10, 75/13). Formalized in MH-889.

Two grounds.

1. *The day.* While the founder's rights are not taken over, federal čl. 66 does not yet govern the appointment: organs of
   'rukovođenje' are appointed 'u skladu s ovim zakonom' only 'Od dana preuzimanja osnivačkih prava' (čl. 234 st. 4), and
   the director is that organ (cantonal čl. 17 st. 1 "Organ rukovođenja Kliničkog centra je direktor."). After a takeover
   made under TK Zakon o zdravstvenoj zaštiti 12/25 the conditions of 1997 end: čl. 221 st. (3) keeps the management and
   leadership 'на начин и под условима утврђеним на дан ступања на снагу овог закона' only 'До преузимања оснивачких права
   као и усклађивања', and čl. 62 st. (10) then has the federal limit. These two states need no reading of čl. 17 st. 2.
2. *The words.* There remain the years 2013–2023, when the canton and the Federation had taken the rights over and no
   cantonal law ended čl. 17. "… na period od četiri godine i može biti ponovo imenovan" says that a director may be
   re-appointed; it does not say how often. Read as not deciding the number, it adds up with the federal limit. In BIH-0462
   the opposite reading was forced by the text's history: the legislature had struck the limit out of that very sentence.
   Čl. 17 st. 2 never had a limit (1/98 and 6/02 do not touch čl. 17), so nothing shows that it means to allow a third
   mandate against another law.

On the wide reading of čl. 17 st. 2 the pair would have collided in 2013–2023 only (`genuine_on_wide_reading`).
-/

namespace BihLaw.Findings.Bih0974

open BihLaw

/-- The founder's rights over the UKC Tuzla when the director's mandate expires. -/
inductive Rights where
  /-- Not taken over (federal čl. 234 st. 3): 2010–2013 and since the repeal of 2023. -/
  | notTaken
  /-- Taken over by the Assembly's decision of 2013, repealed in 2023. -/
  | taken2013
  /-- Taken over after TK 12/25 entered into force (21 August 2025), the UKC aligned with it. -/
  | takenAfter2025
  deriving DecidableEq, Repr

/-- The director's mandate has expired and a public competition was held; the minister proposes the same person and the
Government consents. -/
structure Vacancy where
  rights : Rights
  /-- Consecutive mandates the person has completed as director of the UKC. -/
  mandatesCompleted : Nat
  deriving Repr

/-- What the board does. -/
structure Appointment where
  /-- The same person is appointed again. -/
  reappointed : Bool
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla",
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02",
    article }

def cantonHealthSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о здравственој заштити Тузланског кантона",
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

def federalSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- TK 12/25 čl. 221 st. (3): the earlier conditions of management and leadership last until the takeover and alignment. -/
def endedByTakeover : Exception Vacancy :=
  { source := cantonHealthSrc "čl. 221 st. (3)", holds := fun v => v.rights = .takenAfter2025 }

/-- Čl. 17 st. 2: "Direktora Kliničkog centra, nakon objavljenog javnog konkursa, imenuje Upravni odbor, na prijedlog
ministra uz saglasnost Vlade, na period od četiri godine i može biti ponovo imenovan." Wide reading: a permission for any
number of mandates. -/
def cantonalWide : Norm Vacancy Appointment :=
  { source := cantonSrc "čl. 17 st. 2"
    enacted := 19970729
    scope := fun v => 1 ≤ v.mandatesCompleted
    exceptions := [endedByTakeover]
    deontic := .permission fun _ a => a.reappointed = true }

/-- The same words read as they stand: a director may be re-appointed; for how many mandates is not decided. What the
sentence allows by itself is a re-appointment after the first mandate; of a later one it neither allows nor forbids. -/
def cantonal : Norm Vacancy Appointment :=
  { cantonalWide with scope := fun v => v.mandatesCompleted = 1 }

/-- Čl. 234 st. 3–4: organs of leadership are appointed 'u skladu s ovim zakonom' only 'Od dana preuzimanja'. -/
def untilTakeover : Exception Vacancy :=
  { source := federalSrc "čl. 234 st. 3-4", holds := fun v => v.rights = .notTaken }

/-- Čl. 66 st. 12: "Po isteku mandata isto lice može, na osnovu javnog oglasa, ponovo biti imenovano za direktora u istoj
zdravstvenoj ustanovi, ali najviše za još jedan mandatni period." (a contrario: not after two mandates). -/
def federal : Norm Vacancy Appointment :=
  { source := federalSrc "čl. 66 st. 12"
    enacted := 20100810
    scope := fun v => 2 ≤ v.mandatesCompleted
    exceptions := [untilTakeover]
    deontic := .duty fun _ a => a.reappointed = false }

/-- The rejection of BIH-0974: read as not deciding the number of mandates, čl. 17 st. 2 collides with the federal limit in
no state. -/
theorem not_genuine (v : Vacancy) : ¬ GenuineConflictAt cantonal federal v := by
  intro ⟨⟨h1, h2, _⟩, _⟩
  have e1 : v.mandatesCompleted = 1 := h1.1
  have e2 : 2 ≤ v.mandatesCompleted := h2.1
  omega

/-- Outside the years of the 2013 takeover (so today, and after any later takeover) the reading does not matter: the two
norms never govern together, even on the wide one. -/
theorem not_genuine_wide_outside_2013 (v : Vacancy) (h : v.rights ≠ .taken2013) :
    ¬ GenuineConflictAt cantonalWide federal v := by
  intro ⟨⟨h1, h2, _⟩, _⟩
  cases hr : v.rights with
  | notTaken => exact h2.2 untilTakeover (List.Mem.head _) hr
  | taken2013 => exact h hr
  | takenAfter2025 => exact h1.2 endedByTakeover (List.Mem.head _) hr

/-- What the rejection rests on for 2013–2023: on the wide reading a third mandate then would have been a conflict. -/
theorem genuine_on_wide_reading : GenuineConflict cantonalWide federal := by
  refine ⟨⟨.taken2013, 2⟩, ⟨⟨show 1 ≤ 2 by decide, ?_⟩, ⟨show 2 ≤ 2 by decide, ?_⟩, ⟨true⟩, rfl,
    fun h => Bool.noConfusion h⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he hh
    cases he with
    | head => exact absurd hh (show ¬ Rights.taken2013 = .takenAfter2025 by decide)
    | tail _ h => cases h
  · intro e he hh
    cases he with
    | head => exact absurd hh (show ¬ Rights.taken2013 = .notTaken by decide)
    | tail _ h => cases h

end BihLaw.Findings.Bih0974
