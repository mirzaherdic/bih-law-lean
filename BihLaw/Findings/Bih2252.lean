import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2252: the perpetrator's doctor who does not report an offence against a child: not punished (čl. 345 st. 3) vs punished (čl. 345 st. 4)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1621.

The law: 'Ko zna za učinitelja krivičnog djela za koje se može izreći kazna dugotrajnog zatvora, ili ko samo zna da je takvo djelo učinjeno, pa to ne prijavi, iako od takve
prijave ovisi blagovremeno otkrivanje učinitelja ili krivičnog djela …' (st. 1); an official or responsible person who does not report an offence learnt of on duty, punishable
by five years or more (st. 2). 'Za krivično djelo iz st. 1. i 2. ovog člana neće se kazniti osoba kojoj je učinitelj bračni drug, … ili koja je branitelj, ljekar ili vjerski
ispovjednik učinitelja.' (st. 3). 'Za krivična djela iz st. 1. i 2. ovog člana kaznit će se i doktor medicine, doktor stomatologije, babica ili zdravstveni djelatnik,
psiholog, javni bilježnik i djelatnik socijalne zaštite, ako je krivično djelo učinjeno prema djetetu.' (st. 4).

Modelling choices.
* Conduct: whether the person is punished. St. 3 is the duty not to punish, st. 4 the duty to punish.
* The conditions cross: st. 3 asks for the tie to the perpetrator, whoever the victim; st. 4 for the profession and a child victim, whatever the tie.
* What does 'i' in st. 4 do? Either reading would reconcile the paragraphs, in opposite ways, and the text chooses neither.
  (a) It only adds persons, who need not be officials, to those punished under st. 1 and 2; the exemption for those offences then reaches them too: `no_collision_if_exemption_reaches`.
  In its favour: st. 4 has work of its own for st. 2, and it does not say 'bez obzira na stav 3'.
  (b) It takes the listed professions out of the exemption when the victim is a child: `no_collision_if_child_prevails`. In its favour: st. 4 also names st. 1, whose 'ko'
  already covers every doctor, so there it adds something only against st. 3 (`st4_adds_no_person_to_st1`); and it follows the exemption.
  Each leaves a part of the wording without effect or without support, so both stay controls and the doubt stands in the finding.
* The exemption is not written as an exception of st. 4 for that reason only: against st. 1 and 2, which it was plainly made for, it is one.
-/

namespace BihLaw.Findings.Bih2252

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- A person knows of an offence and does not report it. -/
structure Case where
  /-- The offence can be punished by long-term prison (st. 1). -/
  longTermPrison : Bool
  /-- The offence can be punished by five years of prison or more (st. 2). -/
  fiveYearsOrMore : Bool
  /-- The timely discovery of the offence or perpetrator depends on the report (st. 1). -/
  discoveryDepends : Bool
  /-- The person learnt of it in the performance of their duty (st. 2). -/
  learntOnDuty : Bool
  /-- The person is an official or responsible person (st. 2). -/
  official : Bool
  /-- The person is the perpetrator's kin, partner, defence counsel, doctor or confessor (st. 3). -/
  exemptTie : Bool
  /-- The person is a doctor, dentist, midwife, health worker, psychologist, notary or social protection worker (st. 4). -/
  listedProfession : Bool
  /-- The unreported offence was committed against a child (st. 4). -/
  childVictim : Bool

/-- The conduct of st. 1: anyone. -/
def Conduct1 (s : Case) : Prop := s.longTermPrison = true ∧ s.discoveryDepends = true

/-- The conduct of st. 2, without its condition on the person. -/
def Conduct2 (s : Case) : Prop := s.fiveYearsOrMore = true ∧ s.learntOnDuty = true

/-- St. 3, quoted above: a person with the tie is not punished for the offence of st. 1 or st. 2. Conduct: whether the person is punished. -/
def exemption : Norm Case Bool :=
  { source := kzSource "čl. 345 st. 3"
    scope := fun s => s.exemptTie = true ∧ (Conduct1 s ∨ (s.official = true ∧ Conduct2 s))
    deontic := .duty fun _ punished => punished = false }

/-- St. 4, quoted above: a person of a listed profession is punished for the offences of st. 1 and 2 when the victim is a child. -/
def professions : Norm Case Bool :=
  { source := kzSource "čl. 345 st. 4"
    scope := fun s => s.listedProfession = true ∧ s.childVictim = true ∧ (Conduct1 s ∨ Conduct2 s)
    deontic := .duty fun _ punished => punished = true }

/-- Witness: the perpetrator's own doctor learns that the patient committed a grave offence against a child and tells nobody. -/
def witness : Case :=
  { longTermPrison := true, fiveYearsOrMore := true, discoveryDepends := true, learntOnDuty := true, official := false,
    exemptTie := true, listedProfession := true, childVictim := true }

/-- The witness in words: a doctor of medicine treats the perpetrator, learns that they committed against a child an offence punishable by long-term prison, and does not
report it, though its discovery depends on that. As the perpetrator's doctor they are not punished (st. 3); as a doctor, the victim being a child, they are (st. 4).
Neither paragraph names the other, and each has cases the other lacks: a brother who is no doctor, and a psychologist without any tie. -/
theorem conflict : GenuineConflict exemption professions :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with listedProfession := false }) ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with exemptTie := false }) ⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The two readings of 'i' that would reconcile the paragraphs -/

/-- Reading (a): st. 4 only adds persons, and the exemption reaches them. -/
def professionsIfExempt : Norm Case Bool :=
  { professions with exceptions := [{ source := kzSource "čl. 345 st. 3", holds := fun s => s.exemptTie = true }] }

/-- The doctor would go unpunished. -/
theorem no_collision_if_exemption_reaches (s : Case) : ¬ Collide exemption professionsIfExempt s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- Reading (b): st. 4 takes its cases out of the exemption. -/
def exemptionIfChildPrevails : Norm Case Bool :=
  { exemption with exceptions := [{ source := kzSource "čl. 345 st. 4", holds := professions.scope }] }

/-- The doctor would be punished. -/
theorem no_collision_if_child_prevails (s : Case) : ¬ Collide exemptionIfChildPrevails professions s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- St. 1, quoted above: whoever does not report such an offence is punished. -/
def anyone : Norm Case Bool :=
  { source := kzSource "čl. 345 st. 1", scope := Conduct1, deontic := .duty fun _ punished => punished = true }

/-- For the conduct of st. 1, st. 4 reaches nobody whom st. 1 does not reach already. -/
theorem st4_adds_no_person_to_st1 (s : Case) (_ : professions.scope s) (h : Conduct1 s) : anyone.applies s :=
  Norm.applies_of_no_exceptions rfl h

/-- For the conduct of st. 2 it does: a psychologist in private practice is no official. -/
theorem st4_adds_persons_to_st2 : ∃ s, professions.scope s ∧ ¬ Conduct1 s ∧ s.official = false :=
  ⟨{ witness with longTermPrison := false, exemptTie := false }, ⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩⟩, fun h => Bool.noConfusion h.1, rfl⟩

end BihLaw.Findings.Bih2252
