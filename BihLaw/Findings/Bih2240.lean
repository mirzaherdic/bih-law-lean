import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2240: a responsible person keeps a tax of 60 000 KM from being paid by false data, for the company's gain: six months to five years (čl. 247 st. 1 tač. c) vs one to ten (čl. 273 st. 2)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1611.

The law: 'Odgovorna osoba u pravnoj osobi koja s ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu: … c) uskrati plaćanje poreznih i
drugih fiskalnih obaveza utvrđenih zakonom; … kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 247 st. 1). 'Ko za sebe ili drugog izbjegne plaćanje davanja propisanih poreznim zakonodavstvom u Federaciji ili doprinosa socijalnog osiguranja propisanih u Federaciji, ne dajući
zahtjevane podatke ili dajući lažne podatke o svom stečenom oporezivom prihodu ili o drugim činjenicama koje su od uticaja na utvrđivanje iznosa takvih
obaveza, a iznos obaveze čije se plaćanje izbjegava prelazi 10.000 KM …' (čl. 273 st. 1); '… prelazi 50.000 KM, kaznit će se kaznom zatvora od jedne do deset
godina.' (st. 2).

Modelling choices.
* Situation: a tax the law lays down on a legal person is not paid when due. The unpaid amount is at most 200 000 KM, so neither čl. 247 st. 2 (a gain over
  200 000 KM) nor čl. 273 st. 3 (an evaded amount over 200 000 KM) takes the case. This bound is in the type (`atMost200`), not in one norm.
* 'Uskrati plaćanje' is read as not letting the tax be paid, whatever the means: the text names no means and does not ask for an open refusal. The duty withheld is one
  'utvrđena zakonom', by the law itself, so a tax hidden from the tax body is withheld too. On the reading that čl. 247 means only taxes openly not paid,
  the two never meet: `no_collision_if_open_refusal`.
* Is čl. 273 the special offence of the chapter on taxes? Its conditions are not strictly narrower: it takes anyone, also a private person hiding their own
  income, and needs no aim of gain for a legal person. Nothing in čl. 247 leaves taxes evaded by false data to čl. 273.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela'; it does not say when one act
  is several. The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person,
  by the same conduct, keeps the same tax from the same public purse. The chapters differ (economy, taxes), but the harm of tač. c is the unpaid tax, not a harm to the company, which gains.
  Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 216 st. 2,
  227, 270 and 315 do); the conditions cross, so specialis does not order them either.
-/

namespace BihLaw.Findings.Bih2240

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- A tax laid down by the law of the Federation and not paid. -/
structure Case where
  /-- The offender is a responsible person in the legal person that owes the tax (čl. 2 st. 6). -/
  responsiblePerson : Bool
  /-- The aim is an unlawful property gain for that legal person (čl. 247 st. 1). -/
  aimsAtCompanyGain : Bool
  /-- The offender keeps the tax from being paid ('uskrati plaćanje', 'izbjegne plaćanje'). -/
  withholdsPayment : Bool
  /-- This is done by not giving required data or by giving false data on income or other facts that bear on the amount (čl. 273 st. 1). -/
  falseOrMissingData : Bool
  /-- The amount kept from being paid, in KM. -/
  amount : Nat
  /-- The cases of the highest bands of both articles are left out. -/
  atMost200 : amount ≤ 200000

/-- Čl. 273 st. 2 with st. 1, quoted above. The court may impose one to ten years. -/
def taxEvasion : Norm Case Punishment :=
  { source := kzSource "čl. 273 st. 1, 2"
    scope := fun s => s.withholdsPayment = true ∧ s.falseOrMissingData = true ∧ 50000 < s.amount
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Čl. 247 st. 1 tač. c, quoted above. The court must stay within six months to five years. -/
def abuse : Norm Case Punishment :=
  { source := kzSource "čl. 247 st. 1 tač. c"
    scope := fun s => s.responsiblePerson = true ∧ s.aimsAtCompanyGain = true ∧ s.withholdsPayment = true
    deontic := .duty fun _ p => prisonFromTo 6 60 p }

/-- Witness: a director files a false return, and 60 000 KM of profit tax are not paid. -/
def witness : Case :=
  { responsiblePerson := true, aimsAtCompanyGain := true, withholdsPayment := true, falseOrMissingData := true, amount := 60000,
    atMost200 := by decide }

/-- A private person who hides their own income: čl. 273 only. -/
def privatePerson : Case := { witness with responsiblePerson := false, aimsAtCompanyGain := false }

/-- A director who files a true return and does not pay: čl. 247 only. -/
def openlyUnpaid : Case := { witness with falseOrMissingData := false }

theorem collide : Collide taxEvasion abuse witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .prison 96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem not_narrower : ¬ MoreSpecific taxEvasion abuse ∧ ¬ MoreSpecific abuse taxEvasion :=
  ⟨not_moreSpecific_of (t := privatePerson) ⟨rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1),
    not_moreSpecific_of (t := openlyUnpaid) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1)⟩

/-- The witness in words: a director files a false return so that the company does not pay 60 000 KM of profit tax. As responsible person aiming at an unlawful
gain for the company they keep a tax laid down by law from being paid (čl. 247 st. 1 tač. c); by false data they avoid paying more than 50 000 KM for another (čl. 273 st. 2). Eight
years of prison are allowed by the second and above the ceiling of the first. One act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict taxEvasion abuse :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other way round -/

/-- Čl. 247 as what the court may impose. -/
def abuseMay : Norm Case Punishment := { abuse with deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 273 st. 2 as the band the court must keep, without mitigating circumstances (čl. 50). -/
def taxEvasionMust : Norm Case Punishment := { taxEvasion with deontic := .duty fun _ p => prisonFromTo 12 120 p }

/-- Eight months are allowed by čl. 247 and, without mitigation, below the floor of čl. 273 st. 2. -/
theorem conflict_lower : GenuineConflict abuseMay taxEvasionMust :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      .prison 8, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.2 not_narrower.1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading not taken ('uskrati plaćanje' only where the tax is openly not paid, no data false or missing) nothing collides. -/
theorem no_collision_if_open_refusal (s : Case) :
    ¬ Collide taxEvasion { abuse with scope := fun s => abuse.scope s ∧ s.falseOrMissingData = false } s :=
  fun h => Bool.noConfusion (h.2.1.1.2.symm.trans h.1.1.2.1)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 273 st. 2. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 273 st. 2, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := taxEvasion.source
    scope := taxEvasion.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 120 f.punishment }

/-- The band of čl. 247 st. 1 tač. c, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := abuse.source
    scope := abuse.scope
    deontic := .duty fun _ f => f.first = false → prisonFromTo 6 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2240
