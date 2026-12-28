import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3648: a responsible person keeps a tax of over 50 000 KM from being paid by false data, for the company's gain: six months to five years (čl. 241 st. 1 tač. c) vs one to ten (čl. 267 st. 2)

Krivični zakon Brčko distrikta Bosne i Hercegovine (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2648.

The law: 'Odgovorno lice u pravnom licu koje s ciljem pribavljanja protivpravne imovinske koristi za to pravno lice: … c) uskrati plaćanje poreznih i drugih fiskalnih obaveza utvrđenih
zakonom; … kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 241 st. 1); '… korist koja prelazi 200.000 KM, … od jedne do osam godina.' (st. 2). 'Ko za sebe ili drugoga izbjegne plaćanje
davanja propisanih poreznim zakonodavstvom u Brčko distriktu ili doprinosa socijalnog osiguranja propisanih u Brčko distriktu, ne dajući zahtijevane podatke ili dajući lažne podatke o svom stečenom
oporezivom prihodu ili o drugim činjenicama koje su od uticaja na utvrđivanje iznosa takvih obaveza, a iznos obaveze čije se plaćanje izbjegava prelazi 10.000 KM …' (čl. 267 st. 1); '… prelazi
50.000 KM, kaznit će se kaznom zatvora od jedne do deset godina.' (st. 2); '… prelazi 200.000 KM, … najmanje tri godine.' (st. 3).

Modelling choices.
* 'Uskrati plaćanje' is read as not letting the tax be paid, whatever the means: the text names no means, and the duty is one 'utvrđena zakonom', by the law itself, so a hidden tax is withheld too. If it
  meant only taxes openly not paid, the two would never meet: `no_collision_if_open_refusal`.
* Is čl. 267 the special offence on taxes? Its conditions are not narrower (it asks for no responsible person and no gain for a legal person), and čl. 241 leaves nothing to it.
* The graver paragraphs are exceptions of the milder ones; over 200 000 KM they clash in the same way: `conflict_highest`.
* A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti
  kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the sentence of `conflict` is above a ceiling.
* One offence described twice, or two (čl. 54 st. 1)? The act has no test. Read as one (`docs/method/conflicts.md`, "Two penalty bands for one act"): the same person, act, tax debt and harm; the chapters differ,
  but neither article names a harm that the other leaves out.
  Were they two, each range would bound its own sentence and nothing would collide: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3648

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- A public charge owed by someone is not paid when due. -/
structure Case where
  /-- The offender is a responsible person (čl. 2 st. 5) in the legal person that owes the charge. -/
  responsiblePerson : Bool
  /-- 's ciljem pribavljanja protivpravne imovinske koristi za to pravno lice' (čl. 241 st. 1). -/
  aimsAtCompanyGain : Bool
  /-- A tax or other fiscal duty laid down by law (čl. 241 st. 1 tač. c). -/
  fiscalDuty : Bool
  /-- A charge of the tax legislation in the District, or a social insurance contribution laid down there (čl. 267 st. 1). -/
  districtCharge : Bool
  /-- The offender keeps it from being paid ('uskrati plaćanje', 'izbjegne plaćanje'). -/
  withholdsPayment : Bool
  /-- By not giving required data or giving false data on income or other facts that bear on the amount (čl. 267 st. 1). -/
  falseOrMissingData : Bool
  /-- The amount of the duty whose payment is avoided, in KM. -/
  amount : Nat
  /-- The gain obtained by the offence, in KM (čl. 241 st. 2). -/
  gain : Nat

/-- The act of čl. 267 st. 1, the amount apart. -/
def evades (s : Case) : Prop :=
  s.districtCharge = true ∧ s.withholdsPayment = true ∧ s.falseOrMissingData = true

/-- The offence of čl. 241 st. 1 tač. c. -/
def abuses (s : Case) : Prop :=
  s.responsiblePerson = true ∧ s.aimsAtCompanyGain = true ∧ s.fiscalDuty = true ∧ s.withholdsPayment = true

/-- Čl. 267 st. 2 with st. 1, quoted above; st. 3 is an exception. The court may impose one to ten years. -/
def taxEvasion : Norm Case Punishment :=
  { source := kzSource "čl. 267 st. 1, 2"
    scope := fun s => evades s ∧ 50000 < s.amount
    exceptions := [{ source := kzSource "čl. 267 st. 3", holds := fun s => 200000 < s.amount }]
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Čl. 267 st. 3: 'najmanje tri godine', so up to 20 (čl. 43 st. 1). -/
def taxEvasionHighest : Norm Case Punishment :=
  { source := kzSource "čl. 267 st. 1, 3"
    scope := fun s => evades s ∧ 200000 < s.amount
    deontic := .permission fun _ p => prisonFromTo 36 240 p }

/-- Čl. 241 st. 1 tač. c, quoted above; st. 2 is an exception. The court must stay within six months to five years. -/
def abuse : Norm Case Punishment :=
  { source := kzSource "čl. 241 st. 1 tač. c"
    scope := abuses
    exceptions := [{ source := kzSource "čl. 241 st. 2", holds := fun s => 200000 < s.gain }]
    deontic := .duty fun _ p => prisonFromTo 6 60 p }

/-- Čl. 241 st. 2: one to eight years. -/
def abuseHighest : Norm Case Punishment :=
  { source := kzSource "čl. 241 st. 1 tač. c, st. 2"
    scope := fun s => abuses s ∧ 200000 < s.gain
    deontic := .duty fun _ p => prisonFromTo 12 96 p }

/-- Witness: a director files a false return, and 60 000 KM of profit tax are not paid. -/
def witness : Case :=
  { responsiblePerson := true, aimsAtCompanyGain := true, fiscalDuty := true, districtCharge := true, withholdsPayment := true, falseOrMissingData := true, amount := 60000, gain := 60000 }

/-- A private person who hides their own income: čl. 267 only. -/
def privatePerson : Case := { witness with responsiblePerson := false, aimsAtCompanyGain := false }

/-- A director who files a true return and keeps the tax from being paid: čl. 241 only. -/
def openlyUnpaid : Case := { witness with falseOrMissingData := false }

/-- The witness in words: a director files a false return so that the company does not pay 60 000 KM of profit tax. As responsible person aiming at an unlawful gain for the company they keep a tax laid
down by law from being paid (čl. 241 st. 1 tač. c); by false data they avoid paying more than 50 000 KM for another (čl. 267 st. 2). Eight years are allowed by the second and above the ceiling of the
first. Each article has cases the other lacks. -/
theorem conflict : GenuineConflict taxEvasion abuse :=
  ⟨witness,
    ⟨⟨⟨⟨rfl, rfl, rfl⟩, by decide⟩, by simp [taxEvasion, witness]⟩,
      ⟨⟨rfl, rfl, rfl, rfl⟩, by simp [abuse, witness]⟩,
      .prison 96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := privatePerson) ⟨⟨rfl, rfl, rfl⟩, by decide⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := openlyUnpaid) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 241 st. 1 as what the court may impose, and čl. 267 st. 2 as what it must keep, without mitigation. -/
def abuseMay : Norm Case Punishment := { abuse with deontic := .permission fun _ p => prisonFromTo 6 60 p }
def taxEvasionMust : Norm Case Punishment := { taxEvasion with deontic := .duty fun _ p => prisonFromTo 12 120 p }

/-- The other way round: eight months are allowed by čl. 241 st. 1 and below the floor of čl. 267 st. 2. -/
theorem conflict_lower : GenuineConflict abuseMay taxEvasionMust :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [abuseMay, abuse, witness]⟩,
      ⟨⟨⟨rfl, rfl, rfl⟩, by decide⟩, by simp [taxEvasionMust, taxEvasion, witness]⟩,
      .prison 8, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := openlyUnpaid) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1.2.2))
      (not_moreSpecific_of (t := privatePerson) ⟨⟨rfl, rfl, rfl⟩, by decide⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- 250 000 KM kept from being paid, and gained: 15 years are allowed by čl. 267 st. 3 and above the eight of čl. 241 st. 2. -/
theorem conflict_highest : GenuineConflict taxEvasionHighest abuseHighest :=
  ⟨{ witness with amount := 250000, gain := 250000 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, by decide⟩,
      .prison 180, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { privatePerson with amount := 250000 }) ⟨⟨rfl, rfl, rfl⟩, by decide⟩ (fun h => Bool.noConfusion h.1.1))
      (not_moreSpecific_of (t := { openlyUnpaid with gain := 250000 }) ⟨⟨rfl, rfl, rfl, rfl⟩, by decide⟩ (fun h => Bool.noConfusion h.1.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading not taken ('uskrati plaćanje' only where the tax is openly not paid, no data false or missing) nothing collides. -/
theorem no_collision_if_open_refusal (s : Case) :
    ¬ Collide taxEvasion { abuse with scope := fun s => abuses s ∧ s.falseOrMissingData = false } s :=
  fun h => Bool.noConfusion (h.2.1.1.2.symm.trans h.1.1.1.2.2)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true taxEvasion) (ifTwo false abuse) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3648
