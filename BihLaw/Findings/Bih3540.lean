import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3540: a representative knowingly concludes a contract harmful to the company, for another's gain, loss 20,000 KM: one to five years (čl. 234 st. 2) vs up to three years and a fine (čl. 255 st. 1)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2469.

The law: 'Ko kao predstavnik ili zastupnik pravnog lica koje obavlja privrednu djelatnost, zaključi ugovor za koji zna da je štetan za pravno lice ili zaključi ugovor suprotno ovlaštenjima i
time nanese štetu pravnom licu, kazniće se kaznom zatvora do tri godine i novčanom kaznom.' (čl. 255 st. 1). 'Ko zastupajući imovinske interese nekog lica ili starajući se o njegovoj imovini ne
ispuni svoju dužnost ili zloupotrijebi data mu ovlaštenja u namjeri da time pribavi sebi ili drugom imovinsku korist ili da ošteti lice čije imovinske interese zastupa …' (čl. 234 st. 1).
'Ako je ovim djelom pribavljena imovinska korist ili prouzrokovana šteta u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do pet godina, a ako taj iznos prelazi
50.000 KM, … od dvije do osam godina' (čl. 234 st. 2).

Modelling choices.
* 'Velika šteta' (čl. 255 st. 2, one to ten years) has no amount in the code: an open term. If 20,000 KM is not such a damage, čl. 255 st. 1 applies and four years are above its maximum
  (`conflict`). If it is, čl. 255 st. 2 applies and eight years are above the maximum of čl. 234 st. 2 (`conflict_if_great`). A conflict remains either way: `conflict_either_way`.
* Is čl. 255 the special offence for contracts in business? It is narrower in the victim and the act, not in the aim: čl. 234 needs 'namjera' to obtain a gain or to harm, čl. 255 none. Whoever
  exceeds their powers in a contract and harms the company without either aim falls under čl. 255 only. The basic offence of čl. 234 st. 1 is compared too, since st. 2 grades 'ovo djelo': `basic_cross`.
  If only the first form of čl. 255 were compared and knowing of the harm were already the aim to harm, čl. 255 would be special and displace the whole of čl. 234:
  `settled_if_knowledge_is_aim`. Not taken: the code asks for 'zna' in the one article and for 'namjera' in the other. This is the main doubt.
* 'Nekog lica' (čl. 234) takes in legal persons: where the code means natural persons it says so (čl. 249 st. 1: 'fizičkom ili pravnom licu').
* One offence: the same person, the same contract, the same harm, the loss of the represented company. Neither article names a harm the other leaves out.
* Mitigation (čl. 53, 54) lowers a minimum and never lifts a maximum: the witness sentence is above a maximum.
* Conduct: the term of prison the court determines for the act, in months. A fine beside it is left out: it does not change whether the term is within a band. A statutory band bounds the
  court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide.
* Were the act two offences, čl. 56 st. 1 would have a sentence determined for each and nothing would collide: `no_collision_if_two`. The test is in
  `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act".
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence (as čl. 249 st. 1 does).
-/

namespace BihLaw.Findings.Bih3540

/-- 'Kaznom zatvora od … do …', in months; 'do …' starts at the general minimum of three months (čl. 46 st. 1). -/
def prisonFromTo (lo hi : Nat) (months : Nat) : Prop := lo ≤ months ∧ months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- 'Velika šteta', said of an amount in KM. -/
def greatDamage : OpenTerm Nat :=
  { term := "velika šteta", source := kzSource "čl. 255 st. 2", decidedBy := "the court trying the case",
    why := "the code names no amount for this term, unlike čl. 234 st. 2 and 249 st. 2" }

/-- One act of a person who represents another or cares for their property. Amounts in KM. -/
structure Case where
  /-- Agent or representative of the other ('predstavnik ili zastupnik', čl. 255; 'zastupajući imovinske interese', čl. 234). -/
  represents : Bool
  /-- Cares for the other's property (čl. 234). -/
  caresForProperty : Bool
  /-- The other is a legal person that carries on a business (čl. 255). -/
  businessEntity : Bool
  /-- The act is the conclusion of a contract (čl. 255). -/
  contract : Bool
  /-- The offender knows that the contract is harmful to the legal person (čl. 255, first form). -/
  knowsHarmful : Bool
  /-- The contract is contrary to the powers given (čl. 255, second form). -/
  againstAuthority : Bool
  /-- The offender does not fulfil their duty or abuses the powers given (čl. 234). -/
  breachOrAbuse : Bool
  /-- The aim is a property gain for the offender or another (čl. 234). -/
  aimOfGain : Bool
  /-- The aim is to harm the person represented (čl. 234). -/
  aimOfHarm : Bool
  gain : Nat
  damage : Nat
  /-- The offender is a guardian or an attorney (čl. 234 st. 3). -/
  guardianOrAttorney : Bool
  deriving Repr

/-- The gain obtained or the damage caused is over `n` KM. -/
def Over (n : Nat) (s : Case) : Prop := n < s.gain ∨ n < s.damage

/-- The basic offence of čl. 234 st. 1. -/
def Trust (s : Case) : Prop :=
  (s.represents = true ∨ s.caresForProperty = true) ∧ s.breachOrAbuse = true ∧ (s.aimOfGain = true ∨ s.aimOfHarm = true)

/-- The basic offence of čl. 255 st. 1. -/
def Harmful (s : Case) : Prop :=
  s.represents = true ∧ s.businessEntity = true ∧ s.contract = true ∧ (s.knowsHarmful = true ∨ (s.againstAuthority = true ∧ 0 < s.damage))

/-- The graver bands of čl. 234: over 50,000 KM (st. 2), and a guardian or an attorney with over 20,000 KM (st. 3). -/
def trustGraver : List (Exception Case) :=
  [ { source := kzSource "čl. 234 st. 2", holds := Over 50000 },
    { source := kzSource "čl. 234 st. 3", holds := fun s => s.guardianOrAttorney = true ∧ Over 20000 s } ]

/-- Čl. 234 st. 2, first band, with the conditions of st. 1, quoted above. The court may impose any term of the band. -/
def trust : Norm Case Nat :=
  { source := kzSource "čl. 234 st. 2"
    scope := fun s => Trust s ∧ Over 10000 s
    exceptions := trustGraver
    deontic := .permission fun _ m => prisonFromTo 12 60 m }

/-- Čl. 255 st. 1, quoted above; a great damage takes the case to st. 2. The court must stay within the band. -/
def harmfulContract : Norm Case Nat :=
  { source := kzSource "čl. 255 st. 1"
    scope := Harmful
    exceptions := [{ source := kzSource "čl. 255 st. 2", holds := fun s => greatDamage.Holds s.damage }]
    deontic := .duty fun _ m => prisonFromTo 3 36 m }

/-- Witness: a director sells the company's goods to a friend's firm 20,000 KM below their price, so that the friend profits. -/
def witness : Case :=
  { represents := true, caresForProperty := true, businessEntity := true, contract := true, knowsHarmful := true, againstAuthority := false, breachOrAbuse := true,
    aimOfGain := true, aimOfHarm := false, gain := 20000, damage := 20000, guardianOrAttorney := false }

/-- A person entrusted with a neighbour's savings spends them for their own gain: čl. 234 only. -/
def neighbour : Case := { witness with businessEntity := false, contract := false, knowsHarmful := false }

/-- A representative concludes a contract beyond their powers and so harms the company, without aiming at a gain or at harm: čl. 255 only. -/
def beyondPowers : Case := { witness with knowsHarmful := false, againstAuthority := true, aimOfGain := false }

theorem trust_applies : Trust witness ∧ Over 10000 witness ∧ ∀ e ∈ trustGraver, ¬ e.holds witness := by
  refine ⟨⟨Or.inl rfl, rfl, Or.inl rfl⟩, Or.inl (by decide), ?_⟩
  simp [trustGraver, Over, witness]

theorem harmful_witness : Harmful witness := ⟨rfl, rfl, rfl, Or.inl rfl⟩
theorem harmful_beyondPowers : Harmful beyondPowers := ⟨rfl, rfl, rfl, Or.inr ⟨rfl, by decide⟩⟩
theorem not_trust_beyondPowers : ¬ Trust beyondPowers := fun h => h.2.2.elim Bool.noConfusion Bool.noConfusion
theorem trust_neighbour : Trust neighbour := ⟨Or.inl rfl, rfl, Or.inl rfl⟩
theorem not_harmful_neighbour : ¬ Harmful neighbour := fun h => Bool.noConfusion h.2.1

/-- The witness in words: a director sells the company's goods to a friend's firm 20,000 KM below their price, so that the friend profits. They abuse their powers to obtain a gain for another and
cause a damage over 10,000 KM (čl. 234 st. 2); as representative they conclude a contract they know to be harmful to the company (čl. 255 st. 1). If the damage is not great, four years are within
the first band and above the second, which ends at three years. Each article has cases the other lacks. -/
theorem conflict (h : ¬ greatDamage.Holds witness.damage) : GenuineConflict trust harmfulContract :=
  ⟨witness,
    ⟨⟨⟨trust_applies.1, trust_applies.2.1⟩, trust_applies.2.2⟩,
      ⟨harmful_witness, by intro e he; cases List.mem_singleton.1 he; exact h⟩,
      48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := neighbour) ⟨trust_neighbour, Or.inl (by decide)⟩ not_harmful_neighbour)
      (not_moreSpecific_of (t := beyondPowers) harmful_beyondPowers (fun h => not_trust_beyondPowers h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 255 st. 2: 'Ako je usljed djela iz stava 1. ovog člana nastupila velika šteta za pravno lice, učinilac će se kazniti kaznom zatvora od jedne do deset godina i novčanom kaznom.' -/
def greatHarmfulContract : Norm Case Nat :=
  { source := kzSource "čl. 255 st. 2"
    scope := fun s => Harmful s ∧ greatDamage.Holds s.damage
    exceptions := []
    deontic := .permission fun _ m => prisonFromTo 12 120 m }

/-- Čl. 234 st. 2, first band, as the duty to stay within it. -/
def trustDuty : Norm Case Nat := { trust with deontic := .duty fun _ m => prisonFromTo 12 60 m }

/-- If the damage is great, čl. 255 st. 2 allows eight years and čl. 234 st. 2 ends at five. -/
theorem conflict_if_great (h : greatDamage.Holds witness.damage) : GenuineConflict greatHarmfulContract trustDuty :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨harmful_witness, h⟩,
      ⟨⟨trust_applies.1, trust_applies.2.1⟩, trust_applies.2.2⟩,
      96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := beyondPowers) ⟨harmful_beyondPowers, h⟩ (fun h => not_trust_beyondPowers h.1))
      (not_moreSpecific_of (t := neighbour) ⟨trust_neighbour, Or.inl (by decide)⟩ (fun h => not_harmful_neighbour h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- However the court reads 'velika šteta', the bands that apply collide. -/
theorem conflict_either_way : GenuineConflict trust harmfulContract ∨ GenuineConflict greatHarmfulContract trustDuty :=
  (Classical.em (greatDamage.Holds witness.damage)).elim (fun h => Or.inr (conflict_if_great h)) (fun h => Or.inl (conflict h))

/-- The basic offences cross too: neither article is a special case of the other. -/
theorem basic_cross : (∃ s, Trust s ∧ ¬ Harmful s) ∧ (∃ s, Harmful s ∧ ¬ Trust s) :=
  ⟨⟨neighbour, trust_neighbour, not_harmful_neighbour⟩, ⟨beyondPowers, harmful_beyondPowers, not_trust_beyondPowers⟩⟩

/-- The first form of čl. 255 st. 1 alone. -/
def knownHarmOnly : Norm Case Nat :=
  { harmfulContract with scope := fun s => s.represents = true ∧ s.businessEntity = true ∧ s.contract = true ∧ s.knowsHarmful = true }

/-- The whole of čl. 234, if a contract known to be harmful were by that alone a breach of duty with the aim to harm. -/
def trustByKnowledge : Norm Case Nat :=
  { trust with scope := fun s => (s.represents = true ∨ s.caresForProperty = true) ∧
      ((s.breachOrAbuse = true ∧ (s.aimOfGain = true ∨ s.aimOfHarm = true)) ∨ s.knowsHarmful = true) }

/-- Not taken: on that reading čl. 255 st. 1 is the special offence and prevails. -/
theorem settled_if_knowledge_is_aim : Settled knownHarmOnly trustByKnowledge :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.1, Or.inr h.2.2.2⟩, neighbour, ⟨Or.inl rfl, Or.inl ⟨rfl, Or.inl rfl⟩⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the offence of `trust`. -/
structure Fixing where
  first : Bool
  months : Nat

/-- The band of `trust`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := trust.source, scope := trust.scope, exceptions := trust.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 60 f.months }

/-- The band of `harmfulContract`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := harmfulContract.source, scope := harmfulContract.scope, exceptions := harmfulContract.exceptions
    deontic := .duty fun _ f => f.first = false → prisonFromTo 3 36 f.months }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3540
