import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2247: a representative knowingly concludes a contract harmful to the company, for another's gain: three months to three years (čl. 252 st. 1) vs a fine or up to one year (čl. 297 st. 1)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1613.

The law: 'Ko kao zastupnik ili predstavnik pravne osobe u njezinoj privrednoj aktivnosti sklopi ugovor za koji zna da je za tu pravnu osobu
štetan, ili sklopi ugovor protivno ovlašćenju i time prouzrokuje štetu pravnoj osobi, kaznit će se kaznom zatvora od tri mjeseca do tri godine.'
(čl. 252 st. 1). 'Ko s ciljem da sebi ili drugom pribavi protupravnu imovinsku korist, zastupajući interese neke osobe ili brinući se o njezinoj
imovini ne ispuni svoju na zakonu zasnovanu dužnost ili zloupotrijebi zakonom ili ugovorom data mu ovlašćenja, pa ošteti osobu čije interese
zastupa ili o čijoj se imovini brine, kaznit će se novčanom kaznom ili kaznom zatvora do jedne godine.' (čl. 297 st. 1).

Modelling choices.
* Is čl. 252 special for legal persons? In the person of the victim and in the act (a contract) it is the narrower one, but not in the aim: whoever
  knowingly concludes a harmful contract without seeking an unlawful gain (out of spite, or to keep a post) falls under čl. 252 only. Čl. 297 needs
  that aim. The conditions cross, and specialis, which asks that all of one norm's cases be cases of the other, decides nothing.
* 'Neke osobe' (čl. 297) takes in legal persons: čl. 2 st. 18 defines the 'pravna osoba', and where the KZ means natural persons only it says so
  ('fizička osoba', čl. 2 st. 14). Were čl. 297 for natural persons only, nothing would collide: `no_collision_if_natural_only`.
* The graver paragraphs take their cases out of st. 1, as exceptions: čl. 252 st. 2 (a benefit received or promised, or damage over 200 000 KM) and
  čl. 297 st. 2 ('Staratelj ili advokat').
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* One offence described twice, or two? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person
  concludes the same contract, and the harm is the same, the loss of the represented company. Čl. 297 adds an aim, čl. 252 the contract and the kind of
  victim; neither names a harm the other leaves out. The chapters (economy, property) decide nothing alone. Were they two: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 216 st. 2,
  227, 270 and 315 do).
-/

namespace BihLaw.Findings.Bih2247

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

/-- One act of a person who represents another or cares for their property. Amounts in KM. -/
structure Case where
  /-- The person acts as agent or representative of the other ('zastupnik ili predstavnik', čl. 252; 'zastupajući interese', čl. 297). -/
  represents : Bool
  /-- The person cares for the other's property ('brinući se o njezinoj imovini', čl. 297). -/
  caresForProperty : Bool
  /-- The represented person is a legal person (čl. 2 st. 18). -/
  legalPerson : Bool
  /-- The act is the conclusion of a contract in the legal person's economic activity (čl. 252). -/
  businessContract : Bool
  /-- The offender knows that the contract is harmful to the represented person (čl. 252, first form). -/
  knowsHarmful : Bool
  /-- The contract is contrary to the authority given (čl. 252, second form). -/
  againstAuthority : Bool
  /-- The aim is an unlawful property gain for the offender or another (čl. 297). -/
  aimOfGain : Bool
  /-- The offender does not fulfil a duty based on law, or abuses powers given by law or contract (čl. 297). -/
  breachOrAbuse : Bool
  /-- The damage caused to the represented person. -/
  damage : Nat
  /-- An unlawful benefit, or the promise of one, received for the act (čl. 252 st. 2). -/
  benefitOrPromise : Bool
  /-- The offender is a guardian or an attorney (čl. 297 st. 2). -/
  guardianOrAttorney : Bool
  deriving Repr

/-- Čl. 252 st. 1, quoted above. St. 2: 'Ako je učinitelj krivičnog djela iz stava 1. ovog člana za to primio protupravnu korist ili obećanje koristi ili ako je
krivičnim djelom iz stava 1. ovog člana prouzrokovana šteta koja prelazi 200.000 KM, kaznit će se kaznom zatvora od jedne do deset godina.' The court may
impose any punishment of the band. -/
def harmfulContract : Norm Case Punishment :=
  { source := kzSource "čl. 252 st. 1"
    scope := fun s => s.represents = true ∧ s.legalPerson = true ∧ s.businessContract = true ∧
      (s.knowsHarmful = true ∨ (s.againstAuthority = true ∧ 0 < s.damage))
    exceptions := [{ source := kzSource "čl. 252 st. 2", holds := fun s => s.benefitOrPromise = true ∨ 200000 < s.damage }]
    deontic := .permission fun _ p => prisonFromTo 3 36 p }

/-- Čl. 297 st. 1, quoted above. St. 2: 'Staratelj ili advokat koji učini krivično djelo iz stava 1. ovog člana, kaznit će se kaznom zatvora od tri mjeseca do
tri godine.' The court must stay within the band. -/
def abuseOfTrust : Norm Case Punishment :=
  { source := kzSource "čl. 297 st. 1"
    scope := fun s => s.aimOfGain = true ∧ (s.represents = true ∨ s.caresForProperty = true) ∧ s.breachOrAbuse = true ∧ 0 < s.damage
    exceptions := [{ source := kzSource "čl. 297 st. 2", holds := fun s => s.guardianOrAttorney = true }]
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: a director sells the company's machines, worth 100 000 KM, for 40 000 KM to a friend's firm so that the friend profits, and gets nothing for it. -/
def witness : Case :=
  { represents := true, caresForProperty := true, legalPerson := true, businessContract := true, knowsHarmful := true, againstAuthority := false,
    aimOfGain := true, breachOrAbuse := true, damage := 60000, benefitOrPromise := false, guardianOrAttorney := false }

/-- The same contract out of spite against the owners, nobody's unlawful gain being sought: čl. 252 only. -/
def spite : Case := { witness with aimOfGain := false }

/-- A person entrusted with a neighbour's savings uses the authority for their own gain: čl. 297 only. -/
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
nothing. As representative they conclude, in the company's business, a contract they know to be harmful (čl. 252 st. 1); with the aim of another's unlawful gain they
abuse their powers and harm the company they represent (čl. 297 st. 1). Two years of prison is within the first band and above the second, which ends at one year. One
act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict harmfulContract abuseOfTrust :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := spite) ⟨rfl, rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := neighbour) ⟨rfl, Or.inl rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 297 read for natural persons only. -/
def abuseOfTrustNatural : Norm Case Punishment :=
  { abuseOfTrust with scope := fun s => abuseOfTrust.scope s ∧ s.legalPerson = false }

/-- On that reading nothing collides. -/
theorem no_collision_if_natural_only (s : Case) : ¬ Collide harmfulContract abuseOfTrustNatural s := by
  intro ⟨h, h', _⟩
  exact Bool.noConfusion (h.1.2.1.symm.trans h'.1.2)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 252 st. 1. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 252 st. 1, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := harmfulContract.source
    scope := harmfulContract.scope
    exceptions := harmfulContract.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 3 36 f.punishment }

/-- The band of čl. 297 st. 1, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := abuseOfTrust.source
    scope := abuseOfTrust.scope
    exceptions := abuseOfTrust.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2247
