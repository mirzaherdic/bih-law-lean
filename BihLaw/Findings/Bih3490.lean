import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3490: a responsible person who spends a subsidy for another purpose for the company's gain: six months to five years (čl. 248 st. 1 tač. 5) vs up to three years (čl. 274 st. 2)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2469.

The law: 'Odgovorno lice u privrednom društvu ili drugom subjektu privrednog poslovanja koje u namjeri pribavljanja protivpravne imovinske koristi za svoje ili drugo pravno lice: … 5) namjenska sredstva
sa kojima raspolaže koristi suprotno njihovoj namjeni, … kazniće se kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom.' (čl. 248 st. 1). 'Kaznom iz stava 1. ovoga člana [zatvora do tri
godine i novčanom kaznom] kazniće se i ko dobijeni kredit, investiciona sredstva, subvenciju ili neku drugu pogodnost iskoristi za drugu namjenu od one koja mu je odobrena.' (čl. 274 st. 2).

Modelling choices.
* 'Znatna imovinska korist' and 'znatna šteta' (čl. 248 st. 2, one to ten years) have no amount in the code: open terms. If the sums of the witness are neither, st. 1 applies and four years are above
  the maximum of čl. 274 (`conflict`); if one is, st. 2 applies and eight years are above it too (`conflict_if_substantial`). A conflict remains either way: `conflict_either_way`.
* The graver band of čl. 274 st. 3 is for 'djelom iz stava 1' (getting the money by false data) and leaves the misuse of st. 2 in the band of three years whatever the sum.
* Is čl. 248 the special offence? It adds the person and the aim, but its object is another class: 'namjenska sredstva sa kojima raspolaže', every money with a set purpose, also the company's own
  funds. Čl. 274 has loans, investment money, subsidies and other benefits, received by anyone. The classes are compared whole and the conditions cross. If tač. 5 covered only money of the kinds of
  čl. 274, čl. 248 would be special and prevail: `settled_if_only_granted_money`. Not taken: it uses a wider word. This is the main doubt.
* One offence: the same person spends the same money for the same other purpose; the harm is the same, money lost for the purpose it was given for. Čl. 248 adds an aim, no other harm.
* Mitigation (čl. 53, 54) lowers a minimum and never lifts a maximum: the witness sentence is above a maximum.
* Conduct: the term of prison the court determines for the act, in months. A fine beside it is left out: it does not change whether the term is within a band. A statutory band bounds the
  court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide.
* Were the act two offences, čl. 56 st. 1 would have a sentence determined for each and nothing would collide: `no_collision_if_two`. The test is in
  `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act".
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence (as čl. 249 st. 1 does).
-/

namespace BihLaw.Findings.Bih3490

/-- 'Kaznom zatvora od … do …', in months; 'do …' starts at the general minimum of three months (čl. 46 st. 1). -/
def prisonFromTo (lo hi : Nat) (months : Nat) : Prop := lo ≤ months ∧ months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- 'Znatna imovinska korist', said of an amount in KM. -/
def substantialGain : OpenTerm Nat :=
  { term := "znatna imovinska korist", source := kzSource "čl. 248 st. 2", decidedBy := "the court trying the case",
    why := "the code names no amount for this term, unlike čl. 249 st. 2 and 274 st. 3" }

/-- 'Znatna šteta', said of an amount in KM. -/
def substantialHarm : OpenTerm Nat :=
  { term := "znatna šteta", source := kzSource "čl. 248 st. 2", decidedBy := "the court trying the case",
    why := "the code names no amount for this term, unlike čl. 249 st. 2 and 274 st. 3" }

/-- Someone spends money. Amounts in KM. -/
structure Case where
  /-- It is a loan, investment money, a subsidy or another benefit that was granted for a purpose (čl. 274 st. 2). -/
  granted : Bool
  /-- It is money with a set purpose at the disposal of the person ('namjenska sredstva sa kojima raspolaže', čl. 248 st. 1 tač. 5). -/
  earmarked : Bool
  /-- It is used for another purpose. -/
  otherPurpose : Bool
  /-- A responsible person in a company or other business entity (čl. 248; čl. 123 st. 1 tač. 6). -/
  responsiblePerson : Bool
  /-- The aim is an unlawful property gain for their own or another legal person (čl. 248). -/
  aimOfGain : Bool
  gain : Nat
  damage : Nat
  deriving Repr

/-- The offence of čl. 248 st. 1 tač. 5. -/
def Misuse (s : Case) : Prop := s.responsiblePerson = true ∧ s.aimOfGain = true ∧ s.earmarked = true ∧ s.otherPurpose = true

/-- The ground of čl. 248 st. 2: 'Ako je djelom iz stava 1. ovog člana pribavljena znatna imovinska korist ili je nastupila znatna šteta …'. -/
def Substantial (s : Case) : Prop := substantialGain.Holds s.gain ∨ substantialHarm.Holds s.damage

/-- Čl. 248 st. 1 tač. 5, quoted above; st. 2 takes the graver case. The court may impose any term of the band. -/
def misuse248 : Norm Case Nat :=
  { source := kzSource "čl. 248 st. 1 tač. 5"
    scope := Misuse
    exceptions := [{ source := kzSource "čl. 248 st. 2", holds := Substantial }]
    deontic := .permission fun _ m => prisonFromTo 6 60 m }

/-- Čl. 274 st. 2, quoted above. The court must stay within the band of st. 1. -/
def subsidy274 : Norm Case Nat :=
  { source := kzSource "čl. 274 st. 2"
    scope := fun s => s.granted = true ∧ s.otherPurpose = true
    exceptions := []
    deontic := .duty fun _ m => prisonFromTo 3 36 m }

/-- Witness: the director of a company spends a subsidy of 5,000 KM for machines on the company's old debts. -/
def witness : Case :=
  { granted := true, earmarked := true, otherPurpose := true, responsiblePerson := true, aimOfGain := true, gain := 5000, damage := 5000 }

/-- A farmer spends a subsidy for seed on a car: čl. 274 only. -/
def farmer : Case := { witness with responsiblePerson := false }

/-- A director spends, for the company's unlawful gain, its own money set aside for another purpose; nobody granted it: čl. 248 only. -/
def ownFund : Case := { witness with granted := false }

/-- The witness in words: a director spends a subsidy given to the company for machines on its old debts, to give it money it has no right to. As responsible person they use money with a set purpose
against that purpose, for the company's unlawful gain (čl. 248 st. 1 tač. 5); they use a subsidy for another purpose than the one approved (čl. 274 st. 2). If gain and damage are not substantial, four
years are within the first band and above the second, which ends at three years. Each article has cases the other lacks. -/
theorem conflict (h : ¬ Substantial witness) : GenuineConflict misuse248 subsidy274 :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by intro e he; cases List.mem_singleton.1 he; exact h⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ownFund) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := farmer) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 248 st. 2: 'kazniće se kaznom zatvora od jedne do deset godina i novčanom kaznom'. -/
def graveMisuse248 : Norm Case Nat :=
  { source := kzSource "čl. 248 st. 2"
    scope := fun s => Misuse s ∧ Substantial s
    exceptions := []
    deontic := .permission fun _ m => prisonFromTo 12 120 m }

/-- If gain or damage is substantial, čl. 248 st. 2 allows eight years. -/
theorem conflict_if_substantial (h : Substantial witness) : GenuineConflict graveMisuse248 subsidy274 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, h⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ownFund) ⟨⟨rfl, rfl, rfl, rfl⟩, h⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := farmer) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- However the court reads 'znatna', the bands that apply collide. -/
theorem conflict_either_way : GenuineConflict misuse248 subsidy274 ∨ GenuineConflict graveMisuse248 subsidy274 :=
  (Classical.em (Substantial witness)).elim (fun h => Or.inr (conflict_if_substantial h)) (fun h => Or.inl (conflict h))

/-- Čl. 248 st. 1 tač. 5, if it covered only granted money. -/
def misuseGranted : Norm Case Nat := { misuse248 with scope := fun s => Misuse s ∧ s.granted = true }

/-- Not taken: on that reading čl. 248 st. 1 tač. 5 is the special offence and prevails. -/
theorem settled_if_only_granted_money : Settled misuseGranted subsidy274 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2, h.1.2.2.2⟩, farmer, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the offence of `misuse248`. -/
structure Fixing where
  first : Bool
  months : Nat

/-- The band of `misuse248`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := misuse248.source, scope := misuse248.scope, exceptions := misuse248.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.months }

/-- The band of `subsidy274`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := subsidy274.source, scope := subsidy274.scope, exceptions := subsidy274.exceptions
    deontic := .duty fun _ f => f.first = false → prisonFromTo 3 36 f.months }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3490
