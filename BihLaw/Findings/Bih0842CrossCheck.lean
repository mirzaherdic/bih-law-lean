import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0842, cross-check (MH-1150)

Second formalization, written without reading `BihLaw.Findings.Bih0842` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1150 and the text in `corpus/` of the Okvirni zakon o visokom
obrazovanju u Bosni i Hercegovini (59/07, 59/09, "OZVO") and the Zakon o visokom obrazovanju of Kanton Sarajevo (36/22,
28/25, "ZVO KS").

**The state rule binds the canton.** OZVO čl. 63 st. 1: "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog
obrazovanja uskladit će se s odredbama ovog zakona". St. 2 leaves to the cantons only "pitanja … koja nisu regulirana ovim
zakonom"; who adopts the statute, and after what step, is regulated (čl. 12 st. 2, repeated in čl. 16 st. 2), so st. 2 is
no clause by which čl. 12 yields. Čl. 12 st. 2 has no words such as 'u skladu sa zakonom' that would admit a further step.

**The question** is whether the senate may adopt the statute (or its amendment, ZVO KS čl. 56 st. 5) as things stand.
-/

namespace BihLaw.Findings.Bih0842CrossCheck

open BihLaw

/-- The opinion of the managing board on the proposed statute. -/
inductive Opinion where
  | notObtained
  | negative
  | positive
  deriving DecidableEq, Repr

/-- What the Ministry has answered to the proposed statute (ZVO KS čl. 56 st. 3). -/
inductive Answer where
  | none
  | refused
  | given
  deriving DecidableEq, Repr

/-- A statute (or an amendment of one) before the senate of a higher education institution. -/
structure Situation where
  /-- the institution is a university or a 'visoka škola' (OZVO čl. 10 st. 1; ZVO KS čl. 33 st. 1) -/
  higherEducationInstitution : Bool
  /-- it works in Kanton Sarajevo, under its law (ZVO KS čl. 1 st. 1) -/
  inKantonSarajevo : Bool
  /-- a theological faculty, higher theological school or academy (OZVO čl. 65) -/
  theological : Bool
  opinion : Opinion
  answer : Answer
  /-- days since the Ministry received the proposed statute (0: not sent, or received today) -/
  daysSinceReceipt : Nat
  deriving DecidableEq, Repr

/-- What the senate does. -/
inductive Conduct where
  | adopts
  | doesNotAdopt
  deriving DecidableEq, Repr

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoKs (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- ZVO KS čl. 56 st. 3 and 4: the Ministry answers "u roku od 90 dana od prijema prijedloga statuta"; "Ukoliko se
Ministarstvo u roku iz stava (3) ovog člana ne očituje, smatrat će se da je saglasnost data prećutno." -/
def Consent (s : Situation) : Prop :=
  s.answer = .given ∨ (s.answer = .none ∧ 90 < s.daysSinceReceipt)

/-- OZVO čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije." -/
def theologicalInstitutions : Exception Situation :=
  { source := ozvo "čl. 65", holds := fun s => s.theological = true }

/-- OZVO čl. 12 st. 2: "Statut donosi senat uz prethodno pribavljeno mišljenje upravnog odbora visokoškolske ustanove."
The senate has the power to adopt it once the board's opinion is obtained, whatever the opinion says. That the opinion
must be obtained is a limit of the power, so it is in `allows`. Every higher education institution, public or not,
except the theological ones (čl. 65). -/
def senateAdopts : Norm Situation Conduct :=
  { source := ozvo "čl. 12 st. 2"
    enacted := 20070815
    scope := fun s => s.higherEducationInstitution = true
    exceptions := [theologicalInstitutions]
    deontic := .permission fun s c => c = .adopts ∧ s.opinion ≠ .notObtained }

/-- ZVO KS čl. 56 st. 1: "Prijedlog statuta utvrđuje senat uz prethodno pozitivno mišljenje upravnog odbora visokoškolske
ustanove." Without a positive opinion there is no proposal, so nothing the senate could adopt. -/
def positiveOpinion : Norm Situation Conduct :=
  { source := zvoKs "čl. 56 st. 1"
    enacted := 20220916
    scope := fun s => s.higherEducationInstitution = true ∧ s.inKantonSarajevo = true
    deontic := .duty fun s c => c = .adopts → s.opinion = .positive }

/-- ZVO KS čl. 56 st. 2: "Nakon pribavljanja saglasnosti Ministarstva, senat donosi statut." Čl. 61 st. 1 tač. c)
repeats it ("i uz saglasnost Ministarstva"). The consent may be tacit (`Consent`). -/
def ministryConsent : Norm Situation Conduct :=
  { positiveOpinion with
    source := zvoKs "čl. 56 st. 2"
    deontic := .duty fun s c => c = .adopts → Consent s }

/-- A higher education institution in Sarajevo whose board gave a negative opinion on the proposed statute; the Ministry,
asked ten days ago, has not answered. -/
def witness : Situation :=
  { higherEducationInstitution := true, inKantonSarajevo := true, theological := false, opinion := .negative
    answer := .none, daysSinceReceipt := 10 }

theorem stateApplies {s : Situation} (hi : s.higherEducationInstitution = true) (ht : s.theological = false) :
    senateAdopts.applies s :=
  ⟨hi, by simp [senateAdopts, theologicalInstitutions, ht]⟩

/-- Wherever the board's opinion was obtained and is negative, čl. 12 st. 2 lets the senate adopt and čl. 56 st. 1 does
not. -/
theorem conflict_opinion_at {s : Situation} (hi : s.higherEducationInstitution = true) (hk : s.inKantonSarajevo = true)
    (ht : s.theological = false) (ho : s.opinion = .negative) :
    GenuineConflictAt senateAdopts positiveOpinion s := by
  refine ⟨⟨stateApplies hi ht, Norm.applies_of_no_exceptions rfl ⟨hi, hk⟩, .adopts,
    ⟨rfl, by simp [ho]⟩, fun h => ?_⟩, unsettled_of_order_ne (by simp [senateAdopts, positiveOpinion, ozvo, zvoKs]) id id⟩
  have := h rfl
  simp [ho] at this

/-- Wherever the opinion was obtained, even a positive one, and the Ministry has neither consented nor let 90 days pass,
čl. 12 st. 2 lets the senate adopt and čl. 56 st. 2 does not. -/
theorem conflict_consent_at {s : Situation} (hi : s.higherEducationInstitution = true) (hk : s.inKantonSarajevo = true)
    (ht : s.theological = false) (ho : s.opinion ≠ .notObtained) (hc : ¬ Consent s) : GenuineConflictAt senateAdopts ministryConsent s :=
  ⟨⟨stateApplies hi ht, Norm.applies_of_no_exceptions rfl ⟨hi, hk⟩, .adopts, ⟨rfl, ho⟩,
    fun h => hc (h rfl)⟩,
    unsettled_of_order_ne (by simp [senateAdopts, ministryConsent, positiveOpinion, ozvo, zvoKs]) id id⟩

/-- **The conflict.** The board of a Sarajevo institution gave its opinion, a negative one. The state law asks only that
the opinion be obtained and lets the senate adopt the statute; čl. 56 st. 1 forbids it without a positive opinion. -/
theorem conflict : GenuineConflict senateAdopts positiveOpinion :=
  ⟨witness, conflict_opinion_at rfl rfl rfl rfl⟩

/-- The second half of the claim: the same senate may not adopt without the Ministry's consent either. -/
theorem conflict_consent : GenuineConflict senateAdopts ministryConsent :=
  ⟨witness, conflict_consent_at rfl rfl rfl (by decide) (by simp [Consent, witness])⟩

/-- Control: with a positive opinion and the consent, given or tacit, the canton lets the senate adopt as the state law
does. -/
theorem no_clash_when_both_met {s : Situation} (ho : s.opinion = .positive) (hc : Consent s) :
    ¬ Collide senateAdopts positiveOpinion s ∧ ¬ Collide senateAdopts ministryConsent s :=
  ⟨fun ⟨_, _, _, _, h⟩ => h fun _ => ho, fun ⟨_, _, _, _, h⟩ => h fun _ => hc⟩

end BihLaw.Findings.Bih0842CrossCheck
