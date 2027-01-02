import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2970 (rejected): a craftsman who does not stop or report a disturbance in the shop: 200–400 KM (Kanton 10 Zakon o javnom redu i miru čl. 11 st. 1) vs 1.000–2.000 KM (čl. 11 st. 2)

Formalized in MH-2851. **Result: settled for st. 2**, the special rule for the craftsman.

**The law**: Zakon o javnom redu i miru, Narodne novine Hercegbosanske županije 6/23 with the correction 7/23.
* čl. 11 st. 1: 'Osoba koja se bavi određenom djelatnošću kao osnovnim ili dopunskim zanimanjem (ugostiteljske, zanatske, trgovačke ili druge djelatnosti za koje se izdaje dozvola
  nadležnog tijela) i koja u obavljanju poslova u objektu propusti spriječiti narušavanje javnog reda i mira ili bez odgode dojaviti policiji činjenje prekršaja iz ovoga Zakona,
  iako je to mogla učiniti bez opasnosti za sebe ili drugoga, kaznit će se novčanom kaznom u iznosu od 200,00 KM do 400,00 KM.'
* čl. 11 st. 2: 'Za prekršaj iz stavka (1) ovog članka kaznit će se pravna osoba ili osoba koja obavlja samostalnu poslovnu djelatnost-obrt novčanom kaznom od 1.000,000 do 2.000,00 KM.'
  ('1.000,000' is read as 1.000,00.)

**Why st. 2 is the narrower rule.** It punishes 'prekršaj iz stavka (1)' and adds the person: whoever runs a craft. Its two kinds of offender are different facts and are compared one by one; the legal
person is no case of st. 1. Every craftsman under st. 2 has committed the offence of st. 1, so is a case of st. 1 too.

**What st. 1 keeps.** FBiH Zakon o obrtu i srodnim djelatnostima (Službene novine Federacije BiH 75/21) čl. 2 tač. f: 'srodne djelatnosti su sve registrovane privredne i druge djelatnosti koje obavljaju
fizička lica prema pravilima obavljanja obrta, a koje se ne smatraju obrtom'; čl. 38 st. 3: 'Za obavljanje srodnih djelatnosti fizičko lice mora dobiti odobrenje'. That is a licensed activity and no craft.

**An inference, for this reason**: no fine meets both ranges, so if st. 1 also bounded the craftsman's fine, the words on crafts in st. 2 could never be applied. The same law does this throughout: a general range,
then another for legal persons and craftsmen 'za prekršaj iz stavka (1)' (čl. 14, 15, 16, 25; likewise 8, 32, 33). `settled` proves it by *lex specialis*; `not_genuine_if_st2_takes_its_persons` gives the same
result with st. 2 as an exception of st. 1, also if the reference takes over only the omission and not the occupation.

**Readings not taken**: `conflict_if_compared_whole` (legal persons counted in) and `conflict_if_only_the_omission` (a craftsman in an 'additional' occupation, FBiH čl. 8, counted in) leave the two paragraphs side by side.
-/

namespace BihLaw.Findings.Bih2970

inductive Offender where
  /-- 'osoba koja obavlja samostalnu poslovnu djelatnost-obrt' -/
  | craftsman
  /-- A natural person with a licensed activity that is no craft. -/
  | relatedActivity
  | legalPerson
  /-- Anyone else, as an employee. -/
  | other
  deriving Repr, DecidableEq

structure Situation where
  offender : Offender
  /-- The activity is the person's main or supplementary occupation. -/
  mainOrSupplementary : Bool
  /-- Failed, while working in the premises, to prevent a disturbance or to report an offence to the police at once. -/
  omitted : Bool
  /-- It could be done without danger to anyone. -/
  couldActSafely : Bool
  /-- No graver consequences and mitigating circumstances (FBiH Zakon o prekršajima čl. 19). -/
  mitigating : Bool
  deriving Repr

abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

/-- A fine within a band, or below it from 30 KM with mitigation. -/
def Within (lo hi : Nat) (s : Situation) (c : FineKM) : Prop := c ≤ hi ∧ (lo ≤ c ∨ (s.mitigating = true ∧ 30 ≤ c))

/-- The omission of st. 1, whoever commits it. -/
def Omission (s : Situation) : Prop := s.omitted = true ∧ s.couldActSafely = true

/-- The offence of st. 1: a natural person with a licensed activity as the main or supplementary occupation commits the omission. -/
def OffenceOfSt1 (s : Situation) : Prop :=
  (s.offender = .craftsman ∨ s.offender = .relatedActivity) ∧ s.mainOrSupplementary = true ∧ Omission s

/-- Čl. 11 st. 1 (quoted above). -/
def licensed : Norm Situation FineKM :=
  { source := src "čl. 11 st. 1", scope := OffenceOfSt1, deontic := .duty (Within 200 400) }

/-- Čl. 11 st. 2 (quoted above), for the craftsman. -/
def craft : Norm Situation FineKM :=
  { source := src "čl. 11 st. 2", scope := fun s => OffenceOfSt1 s ∧ s.offender = .craftsman, deontic := .duty (Within 1000 2000) }

/-- A café owner with a registered craft as the main occupation watches a fight in the café and does not call the police, though it is safe to. -/
def cafe : Situation := { offender := .craftsman, mainOrSupplementary := true, omitted := true, couldActSafely := true, mitigating := false }

/-- The same omission by someone with a licensed related activity. -/
def related : Situation := { cafe with offender := .relatedActivity }

/-- The same omission by a company. -/
def company : Situation := { cafe with offender := .legalPerson }

/-- The same omission by a craftsman whose craft is an additional occupation. -/
def additional : Situation := { cafe with mainOrSupplementary := false }

theorem no_common_fine {s : Situation} (h : s.mitigating = false) (c : FineKM) : ¬ (Within 200 400 s c ∧ Within 1000 2000 s c) := by
  intro ⟨⟨h1, _⟩, _, h2⟩
  rcases h2 with h2 | ⟨h2, _⟩
  · exact absurd (Nat.le_trans h2 h1) (by decide)
  · rw [h] at h2; exact Bool.noConfusion h2

/-- The literal collision: for the café owner no amount is within both ranges. -/
theorem collide : Collide licensed craft cafe :=
  ⟨Norm.applies_of_no_exceptions rfl (by simp [licensed, OffenceOfSt1, Omission, cafe]),
    Norm.applies_of_no_exceptions rfl (by simp [craft, OffenceOfSt1, Omission, cafe]), no_common_fine rfl⟩

/-- St. 2 is strictly narrower than st. 1 and prevails: the craftsman pays 1.000 to 2.000 KM. -/
theorem settled : Settled craft licensed :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, related, by simp [licensed, OffenceOfSt1, Omission, related, cafe], by simp [craft, related, cafe]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict licensed craft :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## The same result with st. 2 as an exception -/

/-- St. 2 if 'prekršaj iz stavka (1)' takes over only the omission: every craftsman. -/
def craftByOmission : Norm Situation FineKM :=
  { craft with scope := fun s => s.offender = .craftsman ∧ Omission s }

/-- St. 1 with the persons of st. 2 taken out. -/
def licensedLessSt2 : Norm Situation FineKM :=
  { licensed with exceptions := [{ source := src "čl. 11 st. 2", holds := fun s => s.offender = .craftsman }] }

theorem not_genuine_if_st2_takes_its_persons : ¬ GenuineConflict licensedLessSt2 craftByOmission := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact ha.2 _ (List.mem_singleton.mpr rfl) hb.1.1

/-! ## Readings not taken: st. 1 and 2 side by side -/

theorem conflict_if_only_the_omission : GenuineConflict licensed craftByOmission :=
  ⟨cafe,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [licensed, OffenceOfSt1, Omission, cafe]),
      Norm.applies_of_no_exceptions rfl (by simp [craftByOmission, Omission, cafe]), no_common_fine rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := related) (by simp [licensed, OffenceOfSt1, Omission, related, cafe]) (by simp [craftByOmission, related, cafe]))
      (not_moreSpecific_of (t := additional) (by simp [craftByOmission, Omission, additional, cafe])
        (by simp [licensed, OffenceOfSt1, additional, cafe]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- St. 2 with both its offenders. -/
def craftOrCompany : Norm Situation FineKM :=
  { craft with scope := fun s => (OffenceOfSt1 s ∧ s.offender = .craftsman) ∨ (s.offender = .legalPerson ∧ Omission s) }

theorem conflict_if_compared_whole : GenuineConflict licensed craftOrCompany :=
  ⟨cafe,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [licensed, OffenceOfSt1, Omission, cafe]),
      Norm.applies_of_no_exceptions rfl (by simp [craftOrCompany, OffenceOfSt1, Omission, cafe]), no_common_fine rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := related) (by simp [licensed, OffenceOfSt1, Omission, related, cafe]) (by simp [craftOrCompany, related, cafe]))
      (not_moreSpecific_of (t := company) (by simp [craftOrCompany, Omission, company, cafe]) (by simp [licensed, OffenceOfSt1, company, cafe]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2970
