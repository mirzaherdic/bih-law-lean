import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0158: 45-day rule: the family doctor must refer to the commission (ZZO čl. 74 st. 4) vs no referral for pregnancy-related incapacity (Pravilnik o postupku utvrđivanja privremene spriječenosti za rad čl. 2 st. 1, čl. 6 st. 2–3)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26;
not an official consolidated text, the corpus's consolidation; čl. 74 as replaced by 67/26) and the Fund's
Правилник о поступку утврђивања привремене спријечености за рад (82/26), adopted under ZZO čl. 76 st. 5.
Formalized in MH-128.

ZZO čl. 74: the chosen doctor in the family medicine team establishes temporary incapacity for work of up to
30 continuous days (st. 1), the Fund's commissions beyond that (st. 2). 'Izuzetno od stava 1.', where the
chosen doctor has established incapacity of 45 days or more in total in the previous six months, on the same
or a different diagnosis, then on a new establishment the doctor refers the insured 'bez odlaganja' to the
first-instance commission (st. 4), which then establishes it (st. 7 tač. 2). Absences during hospital
treatment, accompanying a hospitalised person and continuous treatment of a child abroad are not established
under st. 1 to 4 at all (st. 6). The law names no other case. Where it exempts pregnancy, it says so: čl. 80
('osim u slučaju da je uzrok privremene spriječenosti za rad medicinsko stanje povezano sa trudnoćom').

The rulebook copies the rule (čl. 6 st. 2) and then disapplies it: 'Одредба из става 2. овог члана се не
односи на осигуранике Фонда код којих је узрок привремене спријечености за рад медицинско стање повезано са
трудноћом и осигуранике из члана 7. и члана 9. став 3. овог правилника' (čl. 6 st. 3). For them the general
rule of čl. 2 st. 1 stands: the chosen doctor establishes incapacity of up to 30 continuous days.

Modelling choices.
* Situation: an insured worker (osiguranik) whose chosen family doctor is about to establish a new temporary
  incapacity for work: the days of incapacity that doctor established in the previous six months, the cause
  of the new incapacity (pregnancy-related, care of a sick member of the close family, other), whether it is
  a case of ZZO čl. 74 st. 6 (hospital treatment and the like), whether it is a renewed establishment on the
  same diagnosis within six days of an assessment as fit for work (čl. 74 st. 3, rulebook čl. 6 st. 1), and
  the continuous days of the incapacity.
* Conduct: whether the doctor refers the insured to the first-instance commission (`true`) or establishes
  the incapacity himself (`false`).
* The rulebook's permission is čl. 2 st. 1 with its exceptions written in čl. 6: st. 1 (the six-day case)
  and st. 2 (the 45-day rule) as `Exception`s, the latter carrying the carve-outs of st. 3. Čl. 6 st. 3 does
  not state the permission by itself; it lifts st. 2, and čl. 2 st. 1 gives the doctor the competence.
* The law's čl. 74 st. 6 is an `Exception` to st. 4 (the cases are 'ne vrši utvrđivanje u skladu sa st. 1.
  do 4.'). The rulebook's čl. 9 st. 3 carve-out is the same set of cases and is not part of the finding.
* A second collision, care of a sick child (rulebook čl. 6 st. 3 with čl. 7 st. 3), is proved too
  (`collide_care`); whether care is a 'ponovno utvrđivanje privremene spriječenosti za rad' in st. 4 is a
  reading (care is incapacity under čl. 72 st. 1 tač. 4, established by the same doctor under čl. 74 st. 1).
  The main witness is the pregnancy case, where the law's own čl. 80 shows the exemption is not implied.
* No priority clause: the rulebook names the law (čl. 3 st. 1) without a derogation; the law does not leave
  the 45-day rule to the rulebook (čl. 76 st. 6 delegates the procedure, territorial organisation, records,
  recommended durations and documentation). Both are in force: 67/26 (čl. 74) and the rulebook 82/26, whose
  preamble cites 67/26.
-/

namespace BihLaw.Findings.Bih0158

/-- The cause of the new incapacity. -/
inductive Cause where
  /-- A medical condition connected with pregnancy (ZZO čl. 72 st. 1 tač. 9; rulebook čl. 6 st. 3). -/
  | pregnancy
  /-- Care of a sick member of the close family (ZZO čl. 72 st. 1 tač. 4; rulebook čl. 7). -/
  | familyCare
  /-- Any other cause of ZZO čl. 72 st. 1. -/
  | other
  deriving Repr, DecidableEq

/-- An insured worker before a new establishment of temporary incapacity by the chosen family doctor. -/
structure Case where
  /-- Days of temporary incapacity the chosen doctor in the family medicine team established in the
  previous six months, on any diagnosis (ZZO čl. 74 st. 4; rulebook čl. 6 st. 2). -/
  daysInSixMonths : Nat
  /-- The doctor is establishing incapacity anew ('prilikom ponovnog utvrđivanja'). -/
  newEstablishment : Bool
  cause : Cause
  /-- Hospital treatment, accompanying a hospitalised person or continuous treatment of a child abroad
  (ZZO čl. 74 st. 6; rulebook čl. 9 st. 3). -/
  hospitalCase : Bool
  /-- Assessed fit for work and, within the next six days, incapacity on the same diagnosis needed again
  (ZZO čl. 74 st. 3; rulebook čl. 6 st. 1). -/
  sixDayRelapse : Bool
  /-- Continuous days of the incapacity to be established (ZZO čl. 74 st. 1; rulebook čl. 2 st. 1). -/
  continuousDays : Nat
  deriving Repr

/-- Conduct: the doctor refers the insured to the first-instance commission (`true`) or establishes the
incapacity himself (`false`). -/
abbrev Refers := Bool

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања привремене спријечености за рад",
    gazette := "Službeni glasnik Republike Srpske 82/26", article }

/-- ZZO čl. 74 st. 4: "Izuzetno od stava 1. ovog člana, ukoliko je osiguraniku u prethodnih šest mjeseci
izabrani doktor medicine u timu porodične medicine utvrdio privremenu spriječenost za rad u ukupnom trajanju od
45 dana ili duže po osnovu iste ili različite dijagnoze, prilikom ponovnog utvrđivanja privremene spriječenosti
za rad, izabrani doktor medicine u timu porodične medicine osiguranika bez odlaganja upućuje prvostepenoj
komisiji za ocjenu privremene spriječenosti za rad."

Conditions encoded: 45 days or more established in the previous six months, a new establishment. No
condition on the cause ('iste ili različite dijagnoze'). Exception, čl. 74 st. 6: "Privremenom spriječenošću
za rad za koju se ne vrši utvrđivanje u skladu sa st. 1. do 4. ovog člana … smatra se odsustvo sa rada: 1) za
vrijeme bolničkog liječenja, 2) … pratnje … 3) … kontinuiranog liječenja djeteta …". Compliant: referral. -/
def fortyFiveDayRule : Norm Case Refers :=
  { source := zzoSource "čl. 74 st. 4"
    scope := fun s => 45 ≤ s.daysInSixMonths ∧ s.newEstablishment = true
    exceptions := [{ source := zzoSource "čl. 74 st. 6", holds := fun s => s.hospitalCase = true }]
    deontic := .duty fun _ r => r = true }

/-- Rulebook čl. 2 st. 1: "Привремену спријеченост за рад у трајању до 30 дана непрекидно утврђује изабрани
доктор медицине у тиму породичне медицине …". Its exceptions in čl. 6: st. 1 (re-establishment on the same
diagnosis within six days of an assessment as fit: referral), and st. 2 ("Уколико је осигуранику у претходних
шест мјесеци изабрани доктор медицине у тиму породичне медицине утврдио привремену спријеченост за рад у
укупном трајању од 45 дана или дуже …, приликом поновног утврђивања …, изабрани доктор медицине у тиму
породичне медицине осигураника без одлагања упућује надлежној првостепеној комисији"), which st. 3 lifts:
"Одредба из става 2. овог члана се не односи на осигуранике Фонда код којих је узрок привремене спријечености
за рад медицинско стање повезано са трудноћом и осигуранике из члана 7. и члана 9. став 3. овог правилника."

Conditions encoded: up to 30 continuous days. Exceptions: the six-day case (čl. 6 st. 1); the 45-day rule
(čl. 6 st. 2) except for a pregnancy-related cause, care of a family member (čl. 7) and the hospital cases
(čl. 9 st. 3), čl. 6 st. 3. Allowed: the doctor establishes the incapacity himself. -/
def doctorEstablishes : Norm Case Refers :=
  { source := rulebookSource "čl. 2 st. 1, čl. 6 st. 2–3"
    scope := fun s => s.continuousDays ≤ 30
    exceptions :=
      [{ source := rulebookSource "čl. 6 st. 1", holds := fun s => s.sixDayRelapse = true },
       { source := rulebookSource "čl. 6 st. 2–3",
         holds := fun s => 45 ≤ s.daysInSixMonths ∧ s.newEstablishment = true ∧
           s.cause ≠ .pregnancy ∧ s.cause ≠ .familyCare ∧ s.hospitalCase = false }]
    deontic := .permission fun _ r => r = false }

/-- Witness: a pregnant worker whose chosen family doctor established 50 days of incapacity in the last six
months (various diagnoses) now needs about ten days of incapacity for a pregnancy complication; she is not in
hospital and was not assessed fit within the last six days. -/
def witness : Case :=
  { daysInSixMonths := 50, newEstablishment := true, cause := .pregnancy, hospitalCase := false,
    sixDayRelapse := false, continuousDays := 10 }

theorem rulebook_applies (s : Case) (hd : s.continuousDays ≤ 30) (h6 : s.sixDayRelapse = false)
    (hc : s.cause = .pregnancy ∨ s.cause = .familyCare) : doctorEstablishes.applies s := by
  refine ⟨hd, ?_⟩
  intro e he
  simp only [doctorEstablishes, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · simp [h6]
  · rcases hc with hc | hc <;> simp [hc]

theorem law_applies (s : Case) (h45 : 45 ≤ s.daysInSixMonths) (hn : s.newEstablishment = true)
    (hh : s.hospitalCase = false) : fortyFiveDayRule.applies s := by
  refine ⟨⟨h45, hn⟩, ?_⟩
  intro e he
  simp only [fortyFiveDayRule, List.mem_cons, List.mem_nil_iff, or_false] at he
  subst he
  simp [hh]

theorem collide : Collide doctorEstablishes fortyFiveDayRule witness :=
  ⟨rulebook_applies witness (by decide) rfl (Or.inl rfl),
    law_applies witness (by decide) rfl rfl,
    false, rfl, by decide⟩

/-- The witness in words: the chosen family doctor of a pregnant worker established 50 days of incapacity in
the previous six months; she now needs ten days for a pregnancy complication. ZZO čl. 74 st. 4 obliges the
doctor to refer her without delay to the first-instance commission; the rulebook lifts that rule for a
pregnancy-related cause (čl. 6 st. 3) and lets the doctor establish the incapacity himself (čl. 2 st. 1). The
rulebook is a bylaw of the law, neither yields to the other, and specialis and posterior do not reach across
ranks: the collision is genuine. -/
theorem conflict : GenuineConflict doctorEstablishes fortyFiveDayRule :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same collision for care of a sick child: a parent with 45 days of incapacity in the last six months
now needs seven days to nurse a sick child under 15 (rulebook čl. 6 st. 3 with čl. 7 st. 3). -/
def careWitness : Case :=
  { daysInSixMonths := 45, newEstablishment := true, cause := .familyCare, hospitalCase := false,
    sixDayRelapse := false, continuousDays := 7 }

theorem collide_care : Collide doctorEstablishes fortyFiveDayRule careWitness :=
  ⟨rulebook_applies careWitness (by decide) rfl (Or.inr rfl),
    law_applies careWitness (by decide) rfl rfl,
    false, rfl, by decide⟩

/-- For any other cause the rulebook keeps the 45-day rule: no collision. -/
theorem no_collision_other_cause (s : Case) (h : s.cause = .other) :
    ¬ Collide doctorEstablishes fortyFiveDayRule s := by
  intro ⟨⟨_, hex⟩, ⟨⟨h45, hn⟩, hlex⟩, _⟩
  have hh : s.hospitalCase = false := by
    cases hv : s.hospitalCase
    · rfl
    · exact absurd hv (hlex _ (List.Mem.head _))
  exact hex _ (List.Mem.tail _ (List.Mem.head _)) ⟨h45, hn, by simp [h], by simp [h], hh⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (s : Case) (ha : fortyFiveDayRule.applies s) (hb : doctorEstablishes.applies s) :
    Prevails fortyFiveDayRule doctorEstablishes s :=
  (superior_beats_posterior (a := fortyFiveDayRule) (b := doctorEstablishes) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0158
