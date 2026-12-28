import BihLaw.Defeasible

/-!
# BIH-3648, blind cross-check (MH-2723)

Independent second formalization, from the claim and the corpus text only. Čl. 241 st. 1 tač. c punishes the responsible person who, for the
unlawful gain of the legal person, withholds the payment of taxes; čl. 267 st. 2 whoever by false or missing data evades more than 50.000 KM.

The unpaid tax is the harm in both and the debt is the same, so this is one offence described twice. The items of čl. 241 st. 1 are different
acts; tač. c is compared alone.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'; prison lasts from 30 days to 20 years
(čl. 43 st. 1). With 'naročito olakšavajuće okolnosti' the court may go below a minimum (čl. 50, 51), never above a maximum. Sentences
are counted in full months; 30 days are written as one month. The code has no clause that orders these articles.
-/

namespace BihLaw.Findings.Bih3648CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from ten years down to five years (a), from three years to
one (b), from two years to six months (c), from one year to three months (d), below one year to 30 days (e). A minimum between
these steps goes with the step below it. -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi`, with the minimum lowered where čl. 50 is met. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- One person and one tax debt laid down by the tax laws in Brčko District. Amounts in KM. -/
structure Situation where
  /-- 'odgovorno lice u pravnom licu' (čl. 2 st. 5) -/
  responsible : Bool
  /-- 's ciljem pribavljanja protivpravne imovinske koristi za to pravno lice' -/
  forCompanyGain : Bool
  /-- the due tax is not paid: 'uskrati plaćanje', 'izbjegne plaćanje' -/
  unpaid : Bool
  /-- 'ne dajući zahtijevane podatke ili dajući lažne podatke' on facts that bear on the amount -/
  falseOrMissingData : Bool
  /-- 'iznos obaveze čije se plaćanje izbjegava' -/
  amount : Nat
  /-- 'pribavljena imovinska korist' (čl. 241 st. 2) -/
  gain : Nat
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 241 st. 1 tač. c: 'Odgovorno lice u pravnom licu koje s ciljem pribavljanja protivpravne imovinske koristi za to pravno lice: … uskrati plaćanje
poreznih i drugih fiskalnih obaveza utvrđenih zakonom; … kaznit će se kaznom zatvora od šest mjeseci do pet godina.' -/
def abuse : Norm Situation Nat where
  source := kz "čl. 241 st. 1 tač. c, čl. 2 st. 5, čl. 49 st. 1"
  scope s := s.responsible = true ∧ s.forCompanyGain = true ∧ s.unpaid = true
  exceptions := [{ source := kz "čl. 241 st. 2", holds := fun s => 200000 < s.gain }]
  deontic := .permission fun s p => InRange s.mitigating 6 60 p

/-- Čl. 267 st. 2: 'Ko učini krivično djelo iz stava 1 ovoga člana, a iznos obaveze čije se plaćanje izbjegava prelazi 50.000 KM, kaznit će se kaznom
zatvora od jedne do deset godina.' St. 1: 'Ko za sebe ili drugoga izbjegne plaćanje davanja propisanih poreznim zakonodavstvom u Brčko distriktu …, ne
dajući zahtijevane podatke ili dajući lažne podatke o svom stečenom oporezivom prihodu ili o drugim činjenicama …'. The company is 'drugi'. -/
def evasion : Norm Situation Nat where
  source := kz "čl. 267 st. 2, čl. 267 st. 1, čl. 49 st. 1"
  scope s := s.unpaid = true ∧ s.falseOrMissingData = true ∧ 50000 < s.amount
  exceptions := [{ source := kz "čl. 267 st. 3", holds := fun s => 200000 < s.amount }]
  deontic := .duty fun s p => InRange s.mitigating 12 120 p

/-- The director of a company files a false profit tax return, so that the company keeps 80.000 KM of tax. -/
def witness : Situation :=
  { responsible := true, forCompanyGain := true, unpaid := true, falseOrMissingData := true, amount := 80000, gain := 80000
    mitigating := false }

/-- Only čl. 241: true returns, but the director does not have the tax paid. -/
def openRefusal : Situation := { witness with falseOrMissingData := false }

/-- Only čl. 267: a trader evades their own tax. -/
def ownTax : Situation := { witness with responsible := false, forCompanyGain := false }

/-- The conditions cross: the person and the aim on one side, the false data and the amount on the other. Six months are allowed by
čl. 241 st. 1 and forbidden by čl. 267 st. 2. -/
theorem conflict : GenuineConflict abuse evasion := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 6, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := openRefusal) (by simp [abuse, openRefusal, witness]) (by simp [evasion, openRefusal, witness]))
    (not_moreSpecific_of (t := ownTax) (by simp [evasion, ownTax, witness]) (by simp [abuse, ownTax, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [abuse, witness]
  · simp [abuse, witness]
  · simp [evasion, witness]
  · simp [evasion, witness]
  · simp [InRange, witness]
  · simp [InRange, witness]

/-- Čl. 241 st. 1 tač. c if 'uskrati' meant only the open refusal to pay, without false or missing data. -/
def abuseByRefusal : Norm Situation Nat :=
  { abuse with scope := fun s => abuse.scope s ∧ s.falseOrMissingData = false }

/-- Control: on that reading no case falls under both. The words 'uskrati plaćanje' have no such limit. -/
theorem no_common_case_if_refusal_only (s : Situation) : ¬ (abuseByRefusal.applies s ∧ evasion.applies s) := by
  rintro ⟨⟨⟨_, h⟩, _⟩, ⟨⟨_, h', _⟩, _⟩⟩
  rw [h] at h'; cases h'

/-- Control: were the act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange false 6 60 a ∧ InRange false 12 120 b := ⟨6, 24, by simp [InRange]⟩

end BihLaw.Findings.Bih3648CrossCheck
