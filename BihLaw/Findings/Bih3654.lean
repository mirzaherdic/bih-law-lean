import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3654: a representative knowingly concludes a contract harmful to the company, for another's gain: three months to three years (Brčko Krivični zakon čl. 246 st. 1) vs a fine or up to one year (čl. 291 st. 1)

The Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20, consolidated text, with 3/24 and 14/24 applied in corpus/).
Formalized in MH-2653.

The law: 'Ko kao zastupnik ili predstavnik pravnog lica u njegovoj privrednoj djelatnosti sklopi ugovor za koji zna da je za to pravno lice štetan, ili sklopi ugovor protivno
ovlasti i time prouzrokuje štetu pravnom licu, kaznit će se kaznom zatvora od tri mjeseca do tri godine.' (čl. 246 st. 1). 'Ko s ciljem da sebi ili drugome pribavi
protivpravnu imovinsku korist, zastupajući interese nekog lica ili brinući se o njegovoj imovini ne ispuni svoju na zakonu utemeljenu dužnost ili zloupotrijebi zakonom ili
ugovorom date mu ovlasti, pa ošteti lice čije interese zastupa ili o čijoj se imovini brine, kaznit će se novčanom kaznom ili kaznom zatvora do jedne godine.' (čl. 291 st. 1).

Modelling choices.
* Is čl. 246 special for legal persons? In the victim and the act (a contract) it is the narrower one, but not in the aim: whoever knowingly concludes a harmful contract
  without seeking an unlawful gain (out of spite) falls under čl. 246 only. Were it confined to such a gain, it would prevail: `settled_if_always_for_gain`.
* 'Nekog lica' (čl. 291) takes in legal persons: čl. 2 st. 15 defines the 'pravno lice', and where the act means natural persons only it says so ('fizičkih lica',
  čl. 2 st. 43). Were čl. 291 for natural persons only, nothing would collide: `no_collision_if_natural_only`.
* The graver paragraphs take their cases out of st. 1, as exceptions: čl. 246 st. 2 (a benefit received or promised, or damage over 200.000 KM) and čl. 291 st. 2
  ('Staralac ili advokat').
* Čl. 291 st. 3 (damage made good before discovery) lets the court release the offender; the witness has not made it good.
* Conduct: the punishment the court determines for the act. A band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within it, the other the duty to
  stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling. Prison lasts from 30 days, written as one month, to
  20 years (čl. 43 st. 1); terms counted in days are not modelled.
* One offence described twice (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same person concludes the same contract, and the
  harm is the same, the loss of the represented company. Čl. 291 adds an aim, čl. 246 the contract and the kind of victim. Were they two: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence; the conditions cross, so specialis does not
  order them either.
-/

namespace BihLaw.Findings.Bih3654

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
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- One act of a person who represents another or cares for their property. Amounts in KM. -/
structure Case where
  /-- The person acts as agent or representative of the other ('zastupnik ili predstavnik', čl. 246; 'zastupajući interese', čl. 291). -/
  represents : Bool
  /-- The person cares for the other's property ('brinući se o njegovoj imovini', čl. 291). -/
  caresForProperty : Bool
  /-- The represented person is a legal person (čl. 2 st. 15). -/
  legalPerson : Bool
  /-- The act is the conclusion of a contract in the legal person's economic activity (čl. 246). -/
  businessContract : Bool
  /-- The offender knows that the contract is harmful to the represented person (čl. 246, first form). -/
  knowsHarmful : Bool
  /-- The contract is contrary to the authority given (čl. 246, second form). -/
  againstAuthority : Bool
  /-- The aim is an unlawful property gain for the offender or another (čl. 291). -/
  aimOfGain : Bool
  /-- The offender does not fulfil a duty based on law, or abuses powers given by law or contract (čl. 291). -/
  breachOrAbuse : Bool
  /-- The damage caused to the represented person. -/
  damage : Nat
  /-- An unlawful benefit, or the promise of one, received for the act (čl. 246 st. 2). -/
  benefitOrPromise : Bool
  /-- The offender is a guardian or an attorney (čl. 291 st. 2). -/
  guardianOrAttorney : Bool
  deriving Repr

/-- Čl. 246 st. 1, quoted above. St. 2: 'Ako je učinilac krivičnog djela iz stava 1 ovoga člana za to primio protivpravnu korist ili obećanje koristi ili ako je
krivičnim djelom iz stava 1 ovoga člana prouzrokovana šteta koja prelazi 200.000 KM, kaznit će se kaznom zatvora od jedne do deset godina.' The court may
impose any punishment of the band. -/
def harmfulContract : Norm Case Punishment :=
  { source := kzSource "čl. 246 st. 1"
    scope := fun s => s.represents = true ∧ s.legalPerson = true ∧ s.businessContract = true ∧
      (s.knowsHarmful = true ∨ (s.againstAuthority = true ∧ 0 < s.damage))
    exceptions := [{ source := kzSource "čl. 246 st. 2", holds := fun s => s.benefitOrPromise = true ∨ 200000 < s.damage }]
    deontic := .permission fun _ p => prisonFromTo 3 36 p }

/-- Čl. 291 st. 1, quoted above. St. 2: 'Staralac ili advokat koji počini krivično djelo iz stava 1 ovoga člana, kaznit će se kaznom zatvora od tri mjeseca do
tri godine.' The court must stay within the band. -/
def abuseOfTrust : Norm Case Punishment :=
  { source := kzSource "čl. 291 st. 1"
    scope := fun s => s.aimOfGain = true ∧ (s.represents = true ∨ s.caresForProperty = true) ∧ s.breachOrAbuse = true ∧ 0 < s.damage
    exceptions := [{ source := kzSource "čl. 291 st. 2", holds := fun s => s.guardianOrAttorney = true }]
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: a director sells the company's machines, worth 100 000 KM, for 40 000 KM to a friend's firm so that the friend profits, and gets nothing for it. -/
def witness : Case :=
  { represents := true, caresForProperty := true, legalPerson := true, businessContract := true, knowsHarmful := true, againstAuthority := false,
    aimOfGain := true, breachOrAbuse := true, damage := 60000, benefitOrPromise := false, guardianOrAttorney := false }

/-- The same contract out of spite against the owners, nobody's unlawful gain being sought: čl. 246 only. -/
def spite : Case := { witness with aimOfGain := false }

/-- A person entrusted with a neighbour's savings uses the authority for their own gain: čl. 291 only. -/
def neighbour : Case := { witness with legalPerson := false, businessContract := false, knowsHarmful := false }

theorem collide : Collide harmfulContract abuseOfTrust witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩, ⟨⟨rfl, Or.inl rfl, rfl, by decide⟩, ?_⟩, .prison 24, ⟨by decide, by decide⟩,
    fun h => absurd h.2 (by decide)⟩
  · intro e he h
    cases List.mem_singleton.1 he
    rcases h with h | h
    · exact Bool.noConfusion h
    · exact absurd h (by decide)
  · intro e he h
    cases List.mem_singleton.1 he
    exact Bool.noConfusion h

/-- The witness in words: a director sells the company's machines far below their price to a friend's firm, so that the friend profits, and receives and is promised
nothing. As representative they conclude, in the company's business, a contract they know to be harmful (čl. 246 st. 1); with the aim of another's unlawful gain they
abuse their powers and harm the company they represent (čl. 291 st. 1). Two years of prison is within the first band and above the second, which ends at one year. One
act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict harmfulContract abuseOfTrust :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := spite) ⟨rfl, rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := neighbour) ⟨rfl, Or.inl rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other way round -/

/-- Čl. 291 st. 1 as what the court may impose. -/
def trustMay : Norm Case Punishment := { abuseOfTrust with deontic := .permission fun _ p => fineOrPrisonTo 12 p }

/-- Čl. 246 st. 1 as the band the court must keep. Mitigation brings its floor to 30 days of prison (čl. 51 st. 1 tač. e), never to a fine. -/
def contractMust : Norm Case Punishment := { harmfulContract with deontic := .duty fun _ p => prisonFromTo 1 36 p }

/-- A fine is allowed by čl. 291 and never by čl. 246 st. 1, even with mitigation. -/
theorem conflict_fine : GenuineConflict trustMay contractMust :=
  ⟨witness, ⟨collide.2.1, collide.1, .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := neighbour) ⟨rfl, Or.inl rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := spite) ⟨rfl, rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Čl. 291 read for natural persons only. -/
def abuseOfTrustNatural : Norm Case Punishment :=
  { abuseOfTrust with scope := fun s => abuseOfTrust.scope s ∧ s.legalPerson = false }

/-- On that reading nothing collides. -/
theorem no_collision_if_natural_only (s : Case) : ¬ Collide harmfulContract abuseOfTrustNatural s := by
  intro ⟨h, h', _⟩
  exact Bool.noConfusion (h.1.2.1.symm.trans h'.1.2)

/-- Čl. 246 st. 1 if it were confined to contracts made for an unlawful gain that abuse the powers and harm the company. -/
def contractForGain : Norm Case Punishment :=
  { harmfulContract with scope := fun s => harmfulContract.scope s ∧ abuseOfTrust.scope s }

/-- Then čl. 246 is the special offence and prevails. -/
theorem settled_if_always_for_gain : Settled contractForGain abuseOfTrust :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, neighbour, ⟨rfl, Or.inl rfl, rfl, by decide⟩, fun h => Bool.noConfusion h.1.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 246 st. 1. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 246 st. 1, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := harmfulContract.source
    scope := harmfulContract.scope
    exceptions := harmfulContract.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 3 36 f.punishment }

/-- The band of čl. 291 st. 1, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := abuseOfTrust.source
    scope := abuseOfTrust.scope
    exceptions := abuseOfTrust.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3654
