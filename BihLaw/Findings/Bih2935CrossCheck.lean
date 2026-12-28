import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2935, cross-check (MH-2738)

Second formalization, written without reading `BihLaw.Findings.Bih2935` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20):

* čl. 72 st. 1: "Fizičko i pravno lice, koje posjeduje minsko-eksplozivna sredstva, oružje i municiju koji su zaostali iz
  ratnog razdoblja, a koji su Zakonom zabranjeni, može takva … dobrovoljno prijaviti radi predaje nadležnom organu."
* čl. 72 st. 5: a voluntary hand-in is the physical hand-in "prilikom koje je jasno izražena namjera … o trajnom ustupanju
  bez naknade".
* čl. 72 st. 6: "Ako protiv lica iz stava (1) ovog člana prije dobrovoljne predaje nije pokrenut krivični postupak,
  odnosno prekršajni postupak zbog nedopuštenog držanja minsko-eksplozivnih sredstava i oružja, postupak se neće
  pokrenuti."
* čl. 6 st. 2, čl. 7 st. 1 tač. a and st. 2: category A (automatic firearms, explosives) is prohibited. Čl. 65 makes an
  offence of the canton's own only of weapons of category B.

**Federal law.**

* Zakon o krivičnom postupku FBiH (ZKP) čl. 18: "Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je
  učinjeno krivično djelo, osim ako zakonom nije drugačije propisano." Čl. 17: "Krivični postupak se može pokrenuti i
  provesti samo po zahtjevu nadležnog tužitelja."
* Krivični zakon FBiH (KZ) čl. 371 st. 1: "… ko neovlašćeno drži vatreno oružje, municiju ili eksplozivne materije čija
  nabavka građanima uopće nije dozvoljena, kaznit će se kaznom zatvora do tri godine"; st. 2: a larger quantity, one to
  ten years; st. 3: "Ko dobrovoljno preda sredstva iz stava 1. ovog člana nadležnom organu, može se blaže kazniti."
* KZ čl. 122 st. 1: "Amnestijom se osobama koje su njome obuhvaćene daje oslobođenje od krivičnog gonjenja …"; st. 2:
  "Amnestiju za krivična djela propisana ovim i drugim zakonom Federacije može dati Parlament Federacije, a za krivična
  djela propisana zakonom kantona skupština kantona."

*Readings.*

* The cantonal rule names no actor. Only the prosecutor can have criminal proceedings started (ZKP čl. 17), so for these
  proceedings it speaks to the prosecutor.
* "Zakonom" in ZKP čl. 18 is read with KZ čl. 122 st. 2: for an offence of the KZ only a law of the Federation can free a
  person from prosecution, for an offence of a cantonal law the canton's law can. An inference: a standing rule may be no
  "amnestija". `settled_if_any_law` is the reading on which every law counts: then čl. 18 gives way and nothing is left.
* KZ čl. 371 st. 3 has already chosen what a voluntary hand-in brings: a milder sentence, so a trial.
* Whether there is evidence of an offence is for the prosecutor and the court: an open term. Limitation (KZ čl. 15), the prosecutor's discretion
  for minors and legal persons (ZKP čl. 373, 397), immunity (čl. 98) and approval (čl. 223) are exceptions of čl. 18.
* St. 6 is not tied to a date: čl. 72 has no time limit, unlike čl. 73.

*After the comparison with the first module (MH-2738).* Two conditions were added here that the blind version (the commit before) did
not have: "postoje dokazi" is an open term and no plain fact, and members of services who hold weapons under their own
rules are outside the cantonal law (čl. 2 st. 3). Neither changes the result.
-/

namespace BihLaw.Findings.Bih2935CrossCheck

open BihLaw

/-- Whose law makes the act an offence. -/
inductive OffenceOf where
  | federation
  | canton
  deriving Repr, DecidableEq

/-- What the prosecutor does. -/
inductive Conduct where
  | prosecute
  | startNothing
  deriving Repr, DecidableEq

/-- A person had weapons, ammunition or explosives left from the war and hands them in. -/
structure Situation where
  /-- the things were left from the war ("zaostali iz ratnog razdoblja") -/
  leftFromWar : Bool
  /-- the law prohibits them ("koji su Zakonom zabranjeni": čl. 7 st. 1 tač. a, st. 2) -/
  prohibited : Bool
  /-- handed in voluntarily, with the clear will to give them up for good and without payment (čl. 72 st. 1 and 5) -/
  handedIn : Bool
  /-- criminal or misdemeanour proceedings for the holding were started before the hand-in -/
  startedBefore : Bool
  /-- the holding is an offence, of this law (KZ čl. 371 st. 1 or 2: the Federation's) -/
  offence : Option OffenceOf
  /-- a member of a service who has the weapon under the rules of the service (čl. 2 st. 3) -/
  serviceMember : Bool
  /-- a law of the Federation provides otherwise in this case: an amnesty of its Parliament, limitation, discretion for
  a minor or a legal person, immunity, a missing approval -/
  federalLawOtherwise : Bool
  deriving Repr, DecidableEq

def cantonalLaw (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20", article := article }

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, \
      9/09, 12/10, 8/13, 59/14, 74/20",
    article := article }

def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, \
      76/14, 46/16, 75/17, 31/23, 58/25",
    article := article }

/-- The conditions of čl. 72 st. 6: the person and the things of st. 1, the hand-in of st. 5, nothing started before it. -/
def Covered (s : Situation) : Prop :=
  s.serviceMember = false ∧ s.leftFromWar = true ∧ s.prohibited = true ∧ s.handedIn = true ∧ s.startedBefore = false

instance (s : Situation) : Decidable (Covered s) := by unfold Covered; infer_instance

/-- čl. 72 st. 6: "postupak se neće pokrenuti". -/
def noProceedings : Norm Situation Conduct :=
  { source := cantonalLaw "čl. 72 st. 6",
    scope := Covered,
    deontic := .duty fun _ c => c = .startNothing }

/-- ZKP čl. 18: whether there is evidence is weighed in each case. -/
def evidence : OpenTerm Situation :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := zkp "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- ZKP čl. 18, "osim ako zakonom nije drugačije propisano": a law of the Federation (also KZ čl. 122 st. 2, first part). -/
def byFederalLaw : Exception Situation :=
  { source := zkp "čl. 18", holds := fun s => s.federalLawOtherwise = true }

/-- The same words with KZ čl. 122 st. 2, second part: for an offence of the canton's own law, the canton's rule. -/
def byCantonForItsOwnOffence : Exception Situation :=
  { source := kz "čl. 122 st. 2", holds := fun s => s.offence = some .canton ∧ Covered s }

/-- ZKP čl. 18: "Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo". -/
def mustProsecute : Norm Situation Conduct :=
  { source := zkp "čl. 18",
    scope := fun s => s.offence ≠ none ∧ evidence.Holds s,
    exceptions := [byFederalLaw, byCantonForItsOwnOffence],
    deontic := .duty fun _ c => c = .prosecute }

/-- Wherever the cantonal rule covers an offence of the Krivični zakon with evidence and no federal law provides
otherwise, no conduct honours both. -/
theorem collide_of (s : Situation) (hc : Covered s) (ho : s.offence = some .federation) (he : evidence.Holds s)
    (hf : s.federalLawOtherwise = false) : Collide noProceedings mustProsecute s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hc, ⟨⟨by simp [ho], he⟩, ?_⟩, ?_⟩
  · intro e hm
    simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at hm
    rcases hm with rfl | rfl <;> simp [byFederalLaw, byCantonForItsOwnOffence, hf, ho]
  · intro c ⟨h1, h2⟩
    have h1' : c = Conduct.startNothing := h1
    have h2' : c = Conduct.prosecute := h2
    rw [h1'] at h2'
    cases h2'

/-- Two legal orders, and neither law gives way to the other. -/
theorem unsettled : ¬ Settled noProceedings mustProsecute ∧ ¬ Settled mustProsecute noProceedings :=
  unsettled_of_order_ne (by simp [noProceedings, mustProsecute, cantonalLaw, zkp]) (fun h => h) (fun h => h)

/-- An automatic rifle kept since the war. -/
def witness : Situation :=
  { leftFromWar := true, prohibited := true, handedIn := true, startedBefore := false,
    offence := some .federation, serviceMember := false, federalLawOtherwise := false }

/-- The witness: an adult has kept an automatic rifle since the war, knowing that it is prohibited, and hands it in to the police, who
give a receipt; no proceedings had been started.
čl. 72 st. 6 says that no proceedings are started; ZKP čl. 18 obliges the prosecutor to prosecute, KZ čl. 371 st. 3 leaves
only a milder sentence, and no law of the Federation frees the person. -/
theorem conflict (h : Determined [evidence] witness) : GenuineConflict noProceedings mustProsecute :=
  ⟨witness, collide_of witness (by decide) rfl (h _ (List.mem_singleton.2 rfl)) rfl, unsettled⟩

/-- Control: for an offence laid down by the canton's own law the two never collide (KZ čl. 122 st. 2). -/
theorem no_collision_for_cantonal_offence (s : Situation) (ho : s.offence = some .canton) :
    ¬ Collide noProceedings mustProsecute s :=
  fun h => h.2.1.2 byCantonForItsOwnOffence (by simp [mustProsecute]) ⟨ho, h.1.1⟩

/-- ZKP čl. 18 read so that any law, also a canton's, may provide otherwise. -/
def mustProsecuteAnyLaw : Norm Situation Conduct :=
  { mustProsecute with yields := fun src => src.rank = .law }

/-- Control, the reading not taken: then the clause of čl. 18 settles the pair for the cantonal rule. -/
theorem settled_if_any_law : Settled noProceedings mustProsecuteAnyLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, mustProsecuteAnyLaw, noProceedings, mustProsecute, cantonalLaw, zkp])
  | posterior => exact absurd h.1 (by simp [SameOrder, mustProsecuteAnyLaw, noProceedings, mustProsecute, cantonalLaw, zkp])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, mustProsecuteAnyLaw, noProceedings, mustProsecute, cantonalLaw, zkp])
    · exact absurd h.1 (by simp [mustProsecuteAnyLaw, mustProsecute, zkp])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2935CrossCheck
