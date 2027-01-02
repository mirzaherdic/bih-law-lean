import BihLaw.Defeasible

/-!
# BIH-4468: a stranded foreigner and a place in an institution, Županija Zapadnohercegovačka

* The canton's Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (KZ) čl. 7: st. 1 secures its rights to 'državljanima BiH
  koji imaju trajno nastanjenje na području Županije', st. 2 to 'Raseljenim osobama i izbjeglicama koji su uredno prijavljeni na području Županije', st. 3
  to 'Stranim državljanima s trajnim nastanjenjem u Županiji' the rights 'koja su u odnosu na njih utvrđena ovim i Federalnim Zakonom i međunarodnim
  ugovorima'. St. 4: 'Osoba koja nije obuhvaćena stavkom 1. i 2. ovog članka može privremeno ostvariti prava socijalne skrbi, pod uvjetima propisanim ovim
  Zakonom, ako to zahtjevaju životne okolnosti u kojima se našla.'
* KZ čl. 70 (who can have a place in an institution), with čl. 23 (item 2: 'osoba starija od 65 godina života'); čl. 8 st. 1 (no right for who uses it under
  other rules); čl. 119 st. 3 (the centre where a person without usual residence happens to be decides).
* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ) čl. 7 st. 4: 'Prava utvrđena ovim Zakonom ne mogu
  ostvarivati lica koja nisu državljani Bosne i Hercegovine.' FZ čl. 19 st. 1 item 4 and čl. 41: a place in an institution is such a right.

**The right chosen.** A place in an institution: both laws name it (KZ čl. 19 item 4, FZ čl. 19 item 4) and describe it alike (KZ čl. 70 st. 1, FZ čl. 41).
The permanent cash support is not used, since both laws tie it to residence (KZ čl. 22 st. 2, FZ čl. 22 st. 2); nor is the one-off support, which only KZ names.

**The readings taken**, all inferences:

1. The place is one right, which FZ establishes and KZ regulates more closely (FZ čl. 8, 19 st. 2). If KZ gave a right of its own beside it, the federal ban
   would not reach it (`no_collision_if_separate_right`).
2. FZ čl. 12 st. 2 ('Propisima kantona može se proširiti krug korisnika … iz stava 1. ovog člana') lets a canton add kinds of need, which is what its st. 1
   lists, and not lift the ban of čl. 7. Otherwise nothing collides (`no_collision_if_circle_may_be_widened`).
3. KZ čl. 7 st. 4 reaches foreigners: it leaves out only those of st. 1 and 2. If it meant only citizens of BiH who are not settled in the canton, nothing would
   collide (`no_collision_if_only_citizens`).

**Priority.** Two legal orders and no clause by which either gives way.
-/

namespace BihLaw.Findings.Bih4468

open BihLaw

/-- A person who asks a centre in the canton for a place in an institution of social care. -/
structure Applicant where
  citizenOfBiH : Bool
  /-- permanently settled ('trajno nastanjenje') in the canton -/
  settledInCanton : Bool
  /-- a displaced person or refugee duly registered in the canton (KZ čl. 7 st. 2) -/
  registeredRefugee : Bool
  /-- needs constant care and support (KZ čl. 70 st. 1, FZ čl. 41) -/
  needsConstantCare : Bool
  /-- can have that care in a family or in another way -/
  careOtherwise : Bool
  /-- unfit for work in the sense of KZ čl. 23 (KZ čl. 70 st. 2) -/
  unfitForWork : Bool
  /-- uses this right under other rules (KZ čl. 8 st. 1), such as those on foreigners or asylum, or a treaty -/
  sameRightElsewhere : Bool
  deriving Repr, DecidableEq

inductive Act where
  /-- the right to the place is exercised -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

/-- KZ čl. 7 st. 4: 'ako to zahtjevaju životne okolnosti u kojima se našla'. -/
def circumstances : OpenTerm Applicant :=
  { term := "ako to zahtjevaju životne okolnosti u kojima se našla"
    source := cantonal "čl. 7 st. 4"
    decidedBy := "the centre for social work, on appeal the Ministry, under court review"
    why := "the law gives no criteria for which circumstances require it" }

/-- KZ čl. 7 st. 4 with čl. 23 and 70. Conditions: not a citizen of BiH settled in the canton (st. 1), not a registered displaced person or refugee (st. 2); the
circumstances require it; the conditions of the law for the place (čl. 70 st. 1 and 2). Exception: čl. 8 st. 1. Allowed: to exercise the right, for a time. -/
def temporaryRight : Norm Applicant Act :=
  { source := cantonal "čl. 7 st. 4"
    scope := fun s => ¬ (s.citizenOfBiH = true ∧ s.settledInCanton = true) ∧ s.registeredRefugee = false ∧ circumstances.Holds s ∧
      s.needsConstantCare = true ∧ s.careOtherwise = false ∧ s.unfitForWork = true
    exceptions := [ { source := cantonal "čl. 8 st. 1", holds := fun s => s.sameRightElsewhere = true } ]
    deontic := .permission fun _ a => a = .exercise }

/-- FZ čl. 7 st. 4 (quoted above), for the claims to a place it reaches (`reach`). Conditions: the person is not a citizen of BiH. Compliant: the right is not
exercised. -/
def citizensOnlyFor (reach : Applicant → Prop) : Norm Applicant Act :=
  { source := federal "čl. 7 st. 4"
    scope := fun s => s.citizenOfBiH = false ∧ reach s
    deontic := .duty fun _ a => a ≠ .exercise }

/-- The reading taken: the place is a right established by FZ, whoever regulates it more closely. -/
def citizensOnly : Norm Applicant Act := citizensOnlyFor fun _ => True

/-- A traveller of 72, a citizen of another state only, without papers or money, found confused and alone in Ljubuški; no family can be reached, and no rule on
foreigners, asylum or treaty gives a place. -/
def witness : Applicant :=
  { citizenOfBiH := false, settledInCanton := false, registeredRefugee := false, needsConstantCare := true, careOtherwise := false,
    unfitForWork := true, sameRightElsewhere := false }

theorem temporaryRight_applies (h : Determined [circumstances] witness) : temporaryRight.applies witness :=
  ⟨⟨fun hc => Bool.noConfusion hc.1, rfl, h _ (List.mem_cons_self ..), rfl, rfl, rfl⟩, by
      intro e he
      simp only [temporaryRight, List.mem_cons, List.not_mem_nil, or_false] at he
      subst he; simp [witness]⟩

/-- If the centre finds that the traveller's circumstances require it, the cantonal law lets the traveller have a place for a time, which the federal law
denies to everyone who is not a citizen of BiH. -/
theorem conflict (h : Determined [circumstances] witness) : GenuineConflict temporaryRight citizensOnly :=
  ⟨witness, ⟨temporaryRight_applies h, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, .exercise, rfl, fun hn => hn rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls: the readings on which nothing collides -/

/-- If the temporary place were a right the canton gives of its own, the federal ban would not reach it. -/
theorem no_collision_if_separate_right (s : Applicant) : ¬ Collide temporaryRight (citizensOnlyFor fun _ => False) s :=
  fun ⟨_, hb, _⟩ => hb.1.2

/-- FZ čl. 7 st. 4 with čl. 12 st. 2 as an exception for persons the canton has added to the circle, here by KZ čl. 7 st. 4. -/
def citizensOnlyUnlessWidened : Norm Applicant Act :=
  { citizensOnly with exceptions := [ { source := federal "čl. 12 st. 2", holds := temporaryRight.scope } ] }

theorem no_collision_if_circle_may_be_widened (s : Applicant) : ¬ Collide temporaryRight citizensOnlyUnlessWidened s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_cons_self ..) ha.1

/-- KZ čl. 7 st. 4 read as a rule only for citizens of BiH who are not settled in the canton. -/
def temporaryRightOfCitizens : Norm Applicant Act :=
  { temporaryRight with scope := fun s => s.citizenOfBiH = true ∧ temporaryRight.scope s }

theorem no_collision_if_only_citizens (s : Applicant) : ¬ Collide temporaryRightOfCitizens citizensOnly s :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.1.symm.trans hb.1.1)

end BihLaw.Findings.Bih4468
