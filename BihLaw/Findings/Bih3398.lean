import BihLaw.Defeasible

/-!
# BIH-3398: night work forbidden to the mother of a child under three, with no way out by consent (Brčko Zakon o radu čl. 57 st. 1) vs no different treatment by sex in working conditions (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2397. The result rests on the two open terms of čl. 5 of the state law.

**Settled first: čl. 1 of the District's law does not give way.** 'Ovim zakonom propisuju se prava, obaveze i odgovornosti iz radnog odnosa …, ako posebnim zakonom nije drugačije određeno.' The FBiH
and cantonal laws write 'drugim zakonom', any other law, and give way to the state law (BIH-3165, 3394, 3396). The District's law writes 'posebnim zakonom', and uses the words for laws on one matter of
work (čl. 35 st. 5, 61 st. 3, 94 st. 2, 95 st. 3) beside the wider 'zakonom i drugim propisom' (čl. 2 tač. e). The state law covers every person in 'svim oblastima' (čl. 2 st. 2) and says nothing of night work or of mothers' work:
as against a rule on night work it is the general law. The District's law also rules on discrimination itself (čl. 7), so it does not leave that matter to another law.
This is a reading; `settled_if_special_law` shows that on the other one the state law prevails and nothing is left.

**The other clauses.**
* Čl. 57 st. 2 excepts minors only. For the same mothers overtime (čl. 51 st. 3) and redistributed hours (čl. 54 st. 4) are open with their consent; night work is not.
* Čl. 7 st. 3 tač. b (special protection) is an exception 'u smislu stava 1 ovog člana', to the District's own ban. It says nothing of the state law.
* ZZD čl. 24 st. 1 puts the state law first in proceedings under it. Here the employer draws up the roster; no such proceeding is pending.
* ZZD čl. 5 tač. a needs 'privremene posebne mjere'; čl. 57 is not temporary. Tač. g (family relations, protection of children) is reached by `proportionate`.

**Modelling choices.** Who acts: the employer, on a mother's request for the night shift. `givenButForSex` is a fact about the case: the shift goes by a rule under which a man in her place, father of a child of the
same age, gets it. An employer that kept such fathers off the night shift too would treat both alike and is outside the situation; no law makes it do so. 'majci' is read as mothers only: the act has no
clause that its nouns cover both sexes.
-/

namespace BihLaw.Findings.Bih3398

/-- A request for the night shift. -/
structure NightShift where
  mother : Bool
  /-- 'do tri godine života djeteta' -/
  childUnderThree : Bool
  /-- She asks for the shift, so keeping her from it puts her in a worse position (ZZD čl. 3 st. 1: 'nepovoljniji položaj'). -/
  asksForIt : Bool
  /-- A man in the same position is given the shift. -/
  givenButForSex : Bool
  deriving Repr

def labourSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)", article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article := article }

/-- ZZD čl. 5, first sentence. `Holds`: the difference rests on an objective and reasonable justification. -/
def justified (S : Type) : OpenTerm S :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12"
    why := "the law gives no measure of what is objective and reasonable" }

/-- ZZD čl. 5, second sentence, supposing that the measure falls under the list (tač. a to h). `Holds`: it serves a legitimate aim in a reasonable proportion. -/
def proportionate (S : Type) : OpenTerm S :=
  { term := "razuman odnos proporcionalnosti između sredstava koja se koriste i cilja koji se nastoji realizirati"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12"
    why := "a weighing of means and aim for the measures of the list" }

/-- Čl. 57 st. 1: 'Zabranjen je noćni rad … majci s djetetom do tri godine života djeteta.' Both conditions encoded; no exception reaches mothers. The law is in force since 1. 1. 2020 (34/19, čl. 181). -/
def nightBan : Norm NightShift Bool :=
  { source := labourSource "čl. 57 st. 1"
    enacted := 20200101
    scope := fun s => s.mother = true ∧ s.childUnderThree = true
    deontic := .duty fun _ given => given = false }

/-- ZZD čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje … spola'; čl. 6 tač. a: 'rada i radnih uslova'. Conditions encoded: she asks for the shift and a man in her
place gets it. Exceptions: čl. 5, both sentences. -/
def equalTreatment : Norm NightShift Bool :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun s => s.mother = true ∧ s.asksForIt = true ∧ s.givenButForSex = true
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified NightShift).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate NightShift).Holds s }]
    deontic := .duty fun _ given => given = true }

/-- A mother of a child of two and a half years. -/
def witness : NightShift := { mother := true, childUnderThree := true, asksForIt := true, givenButForSex := true }

/-- The witness in words: in a plant that works in shifts, a mother and a father, each with a child of two and a half years and a spouse at home at night, ask for the better paid night shift. He is given it. Čl. 57 forbids
to give it to her, whatever she wishes. The state law forbids to keep her from it for her sex, unless a court finds the ban justified or proportionate under čl. 5. No clause and no rule orders the two laws. -/
theorem conflict (h1 : ¬ (justified NightShift).Holds witness) (h2 : ¬ (proportionate NightShift).Holds witness) :
    GenuineConflict nightBan equalTreatment := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h1 hh
  · exact h2 hh

/-! ## Controls -/

/-- If a court finds the ban justified, nothing collides. -/
theorem no_collision_if_justified (s : NightShift) (h : (justified NightShift).Holds s) : ¬ Collide nightBan equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- The reading of čl. 1 not taken: were the state law a 'posebni zakon', the ban would give way and the pair would be settled. -/
theorem settled_if_special_law :
    Settled equalTreatment { nightBan with yields := fun src => src.act = "Zakon o zabrani diskriminacije" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih3398
