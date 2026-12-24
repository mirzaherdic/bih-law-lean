import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1037: who examines informally acquired knowledge in Bosansko-podrinjski kanton Goražde: an authorised adult education institution (Zakon o obrazovanju odraslih čl. 51 st. 3–4) vs a public school the Government designates (čl. 38)

Formalized in MH-916. Text: Закон о образовању одраслих (Službene novine Bosansko-podrinjskog kantona Goražde 5/15) with
12/19 and 7/26 applied; neither touches čl. 36, 38 or 51.

* Čl. 51 st. 3: 'Одрасли могу доказати знања, вјештине и способности, неовисно о начину на који су стечена, полагањем испита.'
  st. 4: 'Испите из става (3) овога члана организује и проводи установа за образовање одраслих која изводи програм за стицање
  истих знања, вјештина и способности и која добије овлаштење Министарства за провођење испита за верификовање претходно
  стеченог знања, вјештина и компетенција кроз неформално образовање или информално учење.'
* Čl. 38: 'Знања и вјештине стечене путем информалног и самоусмјереног учења верификују се у складу са овим Законом,
  полагањем испита у јавној установи - школи коју одреди Влада.'
* Čl. 13 st. 2: 'Установу за образовање одраслих може основати домаће и страно правно и физичко лице у свим облицима својине.'

**Situation and conduct.** An adult asks an institution to examine what they know; the institution holds the examination or does
not. Čl. 51 st. 4 gives the examination to the authorised institution that runs the programme (`authorisedMayExamine`, a
permission: it confers the power). Čl. 38 places the examination of informal and self-directed learning in the designated public
school, so an institution that is not that school may not hold it (`onlyDesignatedSchool`).

**The authorisation is no breach of čl. 38.** Čl. 51 st. 4 has the Ministry authorise for non-formal education and informal
learning together, and non-formal education is outside čl. 38. A private institution can thus hold a lawful authorisation, whose
words reach informal learning. It is a fact of the situation, not a choice that would avoid the collision.

**Priority.** One act, both provisions from 5/15. The conditions cross: čl. 51 st. 4 also covers non-formal education, čl. 38 also
institutions without programme or authorisation. No clause orders them.

**Readings.** (1) 'у складу са овим Законом' in čl. 38 is read as pointing to how the examination is held (čl. 51 st. 5–7), since
čl. 38 names the place itself. Read as giving way to čl. 51, it would settle the pair (`settled_if_article38_yields`), and the
words 'у јавној установи - школи коју одреди Влада' would decide nothing for an authorised institution. (2) Two different examinations
(a certificate under čl. 51 st. 2, a public document under čl. 36 st. 2) is not what the words say: čl. 38 'верификују се' and
čl. 51 st. 4 'за верификовање' name one act, and čl. 38 is not limited to public documents. (3) Whether čl. 51 st. 4 covers
self-directed learning (st. 3 'неовисно о начину'; st. 4 does not name it) does not matter: the witness learnt informally.
-/

namespace BihLaw.Findings.Bih1037

/-- How the knowledge was acquired (čl. 7 tač. b–d). -/
inductive Learning where
  | nonFormal
  | informal
  | selfDirected
  deriving DecidableEq, Repr

/-- An adult's request that an institution examine previously acquired knowledge. -/
structure Request where
  learning : Learning
  /-- The institution runs the programme for the same knowledge (čl. 51 st. 4). -/
  runsProgramme : Bool
  /-- It has the Ministry's authorisation to hold such examinations (čl. 51 st. 4). -/
  authorised : Bool
  /-- It is the public school the Government designated (čl. 38). -/
  designatedSchool : Bool
  /-- It is an assistant's, master's or craft examination, which čl. 52 st. 1 leaves to the crafts law. -/
  craftExam : Bool
  deriving Repr

/-- What the institution does. -/
inductive Response where
  | holdsExamination
  | declines
  deriving DecidableEq, Repr

def aduSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о образовању одраслих Босанско-подрињског кантона Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/15, 12/19, 7/26", article := article }

/-- Čl. 52 st. 1: 'Полагање помоћничких испита, мајсторских испита и испита о стручној оспособљености за обављање везаних
обрта, … проводи се у складу са одредбама Закона о обрту и сродним дјелатностима'. Added in the cross-check (MH-1214). -/
def craftExams : Exception Request :=
  { source := aduSource "čl. 52 st. 1", holds := fun r => r.craftExam = true }

theorem applies_of_scope {n : Norm Request Response} {r : Request} (hn : n.exceptions = [craftExams]) (hs : n.scope r)
    (hc : r.craftExam = false) : n.applies r :=
  ⟨hs, fun e he h => by
    rw [hn] at he
    cases List.mem_singleton.1 he
    exact Bool.noConfusion (hc.symm.trans h)⟩

/-- Čl. 51 st. 4 with st. 3 (quoted above). Conditions encoded: an adult education institution that runs the programme for the same
knowledge and has the Ministry's authorisation; any way of learning (st. 3). Allowed: holding the examination. -/
def authorisedMayExamine : Norm Request Response :=
  { source := aduSource "čl. 51 st. 4"
    scope := fun r => r.runsProgramme = true ∧ r.authorised = true
    exceptions := [craftExams]
    deontic := .permission fun _ c => c = .holdsExamination }

/-- Čl. 38 (quoted above). Conditions encoded: knowledge from informal or self-directed learning. Compliant: the examination is
held only in the public school the Government designated. -/
def onlyDesignatedSchool : Norm Request Response :=
  { source := aduSource "čl. 38"
    scope := fun r => r.learning = .informal ∨ r.learning = .selfDirected
    exceptions := [craftExams]
    deontic := .duty fun r c => c = .holdsExamination → r.designatedSchool = true }

/-- A self-taught welder asks a private adult education centre in Goražde, which runs a welding programme and has the Ministry's
authorisation. -/
def welder : Request :=
  { learning := .informal, runsProgramme := true, authorised := true, designatedSchool := false, craftExam := false }

theorem not_narrower : ¬ MoreSpecific authorisedMayExamine onlyDesignatedSchool :=
  not_moreSpecific_of (t := { welder with learning := .nonFormal }) ⟨rfl, rfl⟩
    (fun h => h.elim (fun h => Learning.noConfusion h) (fun h => Learning.noConfusion h))

theorem not_narrower' : ¬ MoreSpecific onlyDesignatedSchool authorisedMayExamine :=
  not_moreSpecific_of (t := { welder with authorised := false }) (Or.inl rfl) (fun h => Bool.noConfusion h.2)

/-- The collision, for every authorised institution that is not the designated school. -/
theorem collide_of (r : Request) (hl : r.learning = .informal) (hp : r.runsProgramme = true)
    (ha : r.authorised = true) (hd : r.designatedSchool = false) (hc : r.craftExam = false) :
    Collide authorisedMayExamine onlyDesignatedSchool r :=
  ⟨applies_of_scope rfl ⟨hp, ha⟩ hc, applies_of_scope rfl (Or.inl hl) hc,
    .holdsExamination, rfl, fun h => Bool.noConfusion (hd.symm.trans (h rfl))⟩

/-- The witness: the authorised private centre examines the self-taught welder. It falls under čl. 51 st. 4 because it runs the
programme and has the authorisation, and under čl. 38 because the welder learnt informally. The first lets it hold the
examination; the second leaves it to the designated public school. -/
theorem conflict : GenuineConflict authorisedMayExamine onlyDesignatedSchool :=
  ⟨welder, collide_of welder rfl rfl rfl rfl rfl,
    unsettled_within_act_of_incomparable rfl not_narrower not_narrower'
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: at the designated school nothing collides. -/
theorem apart_at_designated_school (r : Request) (h : r.designatedSchool = true) :
    ¬ Collide authorisedMayExamine onlyDesignatedSchool r :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Reading 1, not taken: 'у складу са овим Законом' makes čl. 38 give way to čl. 51 st. 4. -/
def article38Yielding : Norm Request Response :=
  { onlyDesignatedSchool with yields := fun src => src = aduSource "čl. 51 st. 4" }

theorem settled_if_article38_yields : Settled authorisedMayExamine article38Yielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_narrower' hp.2.2
  | posterior => exact hp.2.2.1 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h

end BihLaw.Findings.Bih1037
