import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0599: where the tax on the salary of a resident under čl. 2 st. 3 who is also a čl. 2 st. 4 resident (or a foreign national) is paid: the taxpayer's place of residence (Zakon o porezu na dohodak FBiH čl. 37 st. 1) or the seat of the employer (čl. 37 st. 2)

Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; the corpus text, the Tax
Administration's unofficial consolidation corrected to the Government register's texts, MH-291). Čl. 37 st. 1 and 2
are 10/08's paragraphs as 7/13 čl. 11 changed them; čl. 2 st. 3 and 5 as 7/13 čl. 1 left them, st. 4 as 7/13 čl. 1
inserted it. Formalized in MH-687.

Law čl. 37 st. 1: "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti iz člana 2. stav (3) ovoga
Zakona, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu prebivališta poreznog obveznika."
St. 2: "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti Federacije iz člana 2. stav (4) ovoga
Zakona i strani državljani, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu gdje se
nalazi sjedište poslodavca, odnosno isplatioca naknade za rad."
Čl. 2 st. 3: "Rezidentom Federacije, u smislu ovog Zakona, smatra se fizičko lice koje: 1) ima prebivalište na
teritoriji Federacije, 2) na teritoriji Federacije neprekidno ili sa prekidima boravi 183 ili više dana u bilo kojem
poreznom periodu, 3) ima prebivalište u Federaciji a na osnovu obavljanja nesamostalne djelatnosti van područja
Federacije ostvaruje prihode iz federalnog budžeta i/ili budžeta Bosne i Hercegovine."
Čl. 2 st. 4: "Izuzetno, rezidentima Federacije smatraju se i fizička lica-povratnici koji su ostvarili povratak na
područje Republike Srpske i/ili Brčko Distrikta kao i druga fizička lica koja imaju prebivalište na području Republike
Srpske i/ili Brčko Distrikta a koja ostvaruju dohodak od nesamostalne djelatnosti kod poslodavaca koji imaju sjedište
na području Federacije."

History (read in the Government register's texts that MH-291 used): 10/08 čl. 37 st. 1 read "koji ostvare
rezidenti" and st. 2 "koji ostvare nerezidenti Federacije i strani državljani"; 7/13 čl. 11 added "iz člana 2. stav
(3) ovoga Zakona," in st. 1 and replaced "nerezidenti Federacije BiH" in st. 2 by "rezidenti Federacije iz člana 2.
stav (4) ovoga Zakona", in the act that inserted čl. 2 st. 4. The overlap of the two paragraphs is older than 7/13
(a resident foreign national was in both in 10/08); 7/13 added the second one (a čl. 2 st. 4 person who also stays
183 days).

Modelling choices.
* **A place is a number** (`Nat`, one per municipality: the place of the taxpayer's prebivalište and the seat of the
  employer or payer). The tax on one salary is paid once, by one place (the conduct); each paragraph fixes it.
* **Čl. 2 st. 3 is three alternatives** (tač. 1–3, "ili" by enumeration of who "smatra se" resident); tač. 3 also
  requires a prebivalište in the Federation, so it adds no case to tač. 1 but is encoded as written.
* **Čl. 2 st. 4**: the closing "a koja ostvaruju dohodak … kod poslodavaca koji imaju sjedište na području Federacije"
  is read as binding both groups (the returnees to the RS or Brčko and the other persons resident there). Read as
  binding only the second group, st. 4 is wider; the witness (second group, Federation employer) and both
  `not_moreSpecific` cases are the same under either reading.
* **"strani državljani"** is a yes/no fact (`foreignNational`); nothing in the act limits it to non-residents. The
  main witness does not use it.
* **"utvrđen u skladu sa članom 27."** (the advance withheld on salary, both paragraphs alike) is `byArticle27`.
* **Čl. 3** (diplomatic and consular staff, UN programme staff, OHR employees: "ne podliježu" the tax) takes its
  persons out of both paragraphs alike: one `Exception` on each norm.
* Neither paragraph says it yields to the other or applies "bez obzira na" it; one act, so no *lex posterior*; their
  conditions cross (`not_moreSpecific`), so no *lex specialis*: `unsettled_within_act_of_incomparable`.
* Not used: čl. 37 st. 7 (tax from several different sources); the witness has one employer and one source.
-/

namespace BihLaw.Findings.Bih0599

open BihLaw

/-- One employee's income tax on salary for one tax period, with the facts čl. 2 and čl. 37 test. -/
structure Employee where
  /-- Has a prebivalište on the territory of the Federation (čl. 2 st. 3 tač. 1). -/
  residenceInFbih : Bool
  /-- Days stayed on the territory of the Federation in the tax period, with or without breaks (čl. 2 st. 3 tač. 2). -/
  daysInFbih : Nat
  /-- Earns income from the Federation's or the State's budget for employment outside the Federation (čl. 2 st. 3
  tač. 3). -/
  budgetPaidAbroad : Bool
  /-- A returnee who returned to the Republika Srpska and/or Brčko District (čl. 2 st. 4). -/
  returneeRsBd : Bool
  /-- Has a prebivalište in the Republika Srpska and/or Brčko District (čl. 2 st. 4). -/
  residenceInRsBd : Bool
  /-- Earns the salary from an employer whose seat is in the Federation (čl. 2 st. 4). -/
  employerSeatInFbih : Bool
  /-- A foreign national (čl. 37 st. 2: "strani državljani"). -/
  foreignNational : Bool
  /-- The tax is on income from employment and determined under čl. 27 (čl. 37 st. 1 and 2). -/
  byArticle27 : Bool
  /-- A person čl. 3 exempts from the tax (st. 1 tač. 1–7, st. 2). -/
  exemptArt3 : Bool
  /-- The place of the taxpayer's prebivalište (čl. 37 st. 1). -/
  residencePlace : Nat
  /-- The place of the seat of the employer or payer (čl. 37 st. 2). -/
  seatPlace : Nat
  deriving Repr

/-- The place by which the tax is paid. -/
abbrev Place := Nat

/-- Čl. 2 st. 3: a resident under tač. 1, 2 or 3. -/
def residentArt2_3 (s : Employee) : Prop :=
  s.residenceInFbih = true ∨ 183 ≤ s.daysInFbih ∨ (s.residenceInFbih = true ∧ s.budgetPaidAbroad = true)

/-- Čl. 2 st. 4: a returnee to, or a person resident in, the RS or Brčko District, earning from an employer seated in
the Federation. -/
def residentArt2_4 (s : Employee) : Prop :=
  (s.returneeRsBd = true ∨ s.residenceInRsBd = true) ∧ s.employerSeatInFbih = true

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

/-- Čl. 3 st. 1 ("Obavezi obračunavanja i plaćanja poreza na dohodak ne podliježu sljedeća fizička lica …") and st. 2
("Oporezivanju ne podliježu fizička lica - rezidenti Federacije koja se nalaze u radnom odnosu sa Uredom visokog
predstavnika …"). -/
def exemption : Exception Employee :=
  { source := src "čl. 3", holds := fun s => s.exemptArt3 = true }

/-- Čl. 37 st. 1 (7/13 čl. 11): "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti iz člana 2. stav
(3) ovoga Zakona, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu prebivališta poreznog
obveznika."

Conditions encoded: the tax on salary determined under čl. 27, of a resident under čl. 2 st. 3 (tač. 1, 2 or 3).
Fixed: the place of the taxpayer's prebivalište. Exception: čl. 3. -/
def byResidence : Norm Employee Place :=
  { source := src "čl. 37 st. 1"
    scope := fun s => s.byArticle27 = true ∧ residentArt2_3 s
    exceptions := [exemption]
    deontic := .duty fun s p => p = s.residencePlace }

/-- Čl. 37 st. 2 (7/13 čl. 11): "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti Federacije iz
člana 2. stav (4) ovoga Zakona i strani državljani, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se
prema mjestu gdje se nalazi sjedište poslodavca, odnosno isplatioca naknade za rad."

Conditions encoded: the tax on salary determined under čl. 27, of a resident under čl. 2 st. 4 or of a foreign
national (two groups, each on its own). Fixed: the place of the employer's (payer's) seat. Exception: čl. 3. -/
def bySeat : Norm Employee Place :=
  { source := src "čl. 37 st. 2"
    scope := fun s => s.byArticle27 = true ∧ (residentArt2_4 s ∨ s.foreignNational = true)
    exceptions := [exemption]
    deontic := .duty fun s p => p = s.seatPlace }

/-- Main witness: a citizen of Bosnia and Herzegovina (not a foreign national) with a prebivalište in Bijeljina (RS,
place 1), employed by a company seated in Tuzla (place 2), who rents a flat in Tuzla and stays there on working days,
200 days in the tax period. -/
def rsCommuter : Employee :=
  { residenceInFbih := false, daysInFbih := 200, budgetPaidAbroad := false, returneeRsBd := false,
    residenceInRsBd := true, employerSeatInFbih := true, foreignNational := false, byArticle27 := true,
    exemptArt3 := false, residencePlace := 1, seatPlace := 2 }

theorem byResidence_applies : byResidence.applies rsCommuter :=
  ⟨⟨rfl, Or.inr (Or.inl (by decide))⟩, fun e he hh => by
    simp only [byResidence, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion (hh : rsCommuter.exemptArt3 = true)⟩

theorem bySeat_applies : bySeat.applies rsCommuter :=
  ⟨⟨rfl, Or.inl ⟨Or.inr rfl, rfl⟩⟩, fun e he hh => by
    simp only [bySeat, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion (hh : rsCommuter.exemptArt3 = true)⟩

theorem collide : Collide byResidence bySeat rsCommuter :=
  ⟨byResidence_applies, bySeat_applies, fun p ⟨h₁, h₂⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩

/-- A citizen with a prebivalište in the Federation, not resident in the RS or Brčko: st. 1 governs, st. 2 does not. -/
def fbihCitizen : Employee :=
  { rsCommuter with residenceInFbih := true, residenceInRsBd := false, residencePlace := 2 }

/-- A foreign national without a prebivalište in the Federation, on a 30-day assignment there: st. 2 governs, st. 1
does not (a non-resident, čl. 2 st. 5). -/
def foreignWorker : Employee :=
  { rsCommuter with daysInFbih := 30, residenceInRsBd := false, foreignNational := true, residencePlace := 7 }

theorem not_moreSpecific : ¬ MoreSpecific byResidence bySeat ∧ ¬ MoreSpecific bySeat byResidence := by
  refine ⟨not_moreSpecific_of (t := fbihCitizen) ⟨rfl, Or.inl rfl⟩ ?_,
          not_moreSpecific_of (t := foreignWorker) ⟨rfl, Or.inr rfl⟩ ?_⟩
  · intro ⟨_, h⟩
    rcases h with ⟨h, _⟩ | h
    · rcases h with h | h
      · exact Bool.noConfusion (h : fbihCitizen.returneeRsBd = true)
      · exact Bool.noConfusion (h : fbihCitizen.residenceInRsBd = true)
    · exact Bool.noConfusion (h : fbihCitizen.foreignNational = true)
  · intro ⟨_, h⟩
    rcases h with h | h | ⟨h, _⟩
    · exact Bool.noConfusion (h : foreignWorker.residenceInFbih = true)
    · exact absurd (h : 183 ≤ 30) (by decide)
    · exact Bool.noConfusion (h : foreignWorker.residenceInFbih = true)

theorem unsettled : ¬ Settled byResidence bySeat ∧ ¬ Settled bySeat byResidence :=
  unsettled_within_act_of_incomparable rfl not_moreSpecific.1 not_moreSpecific.2
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a citizen of Bosnia and Herzegovina whose prebivalište is in Bijeljina (Republika Srpska)
works for a company seated in Tuzla and stays in the Federation on working days, 200 days in the year. That person is a
resident of the Federation under čl. 2 st. 3 tač. 2 (183 or more days' stay) and under čl. 2 st. 4 (a person resident
in the RS earning a salary from an employer seated in the Federation). The employer withholds the advance on the
salary under čl. 27. Čl. 37 st. 1 has that tax paid by the place of the prebivalište (Bijeljina), st. 2 by the
employer's seat (Tuzla); the tax is paid once, so no payment honours both. Both paragraphs are of one act (7/13 wrote
both as they stand), neither yields or overrides, and their conditions cross, so no reconciling rule decides. -/
theorem conflict : GenuineConflict byResidence bySeat :=
  ⟨rsCommuter, collide, unsettled⟩

/-- Second witness (the shape of the claim's first case): a foreign national, not a citizen of Bosnia and Herzegovina,
with a prebivalište in Mostar (place 3), employed by a company seated in Sarajevo (place 4). The act itself speaks of
foreign nationals "koja imaju prebivalište na teritoriji Federacije" (čl. 3 st. 1 tač. 2–4, 6, 7: "ukoliko nisu
državljani Bosne i Hercegovine"); whether and how a foreign national registers a prebivalište is a matter of the State
law on aliens, not in `corpus/`. -/
def foreignResident : Employee :=
  { rsCommuter with residenceInFbih := true, daysInFbih := 365, residenceInRsBd := false, employerSeatInFbih := true,
                    foreignNational := true, residencePlace := 3, seatPlace := 4 }

theorem conflict_foreignResident : GenuineConflictAt byResidence bySeat foreignResident := by
  refine ⟨⟨⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ⟨⟨rfl, Or.inr rfl⟩, ?_⟩,
           fun p ⟨h₁, h₂⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩, unsettled⟩ <;>
  · intro e he hh
    simp only [byResidence, bySeat, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion (hh : foreignResident.exemptArt3 = true)

/-- Control: where the place of prebivalište is the employer's seat (a person resident in Tuzla working for a Tuzla
company), the two paragraphs name one place and nothing collides. -/
theorem no_collision_same_place (s : Employee) (h : s.residencePlace = s.seatPlace) :
    ¬ Collide byResidence bySeat s :=
  fun ⟨_, _, hc⟩ => hc s.seatPlace ⟨h.symm ▸ rfl, rfl⟩

/-- Control: a person čl. 3 exempts falls under neither paragraph. -/
theorem no_collision_exempt (s : Employee) (h : s.exemptArt3 = true) : ¬ Collide byResidence bySeat s :=
  fun ⟨⟨_, hall⟩, _, _⟩ => hall exemption (List.mem_singleton.mpr rfl) h

/-- Control: a citizen with neither a prebivalište in the RS or Brčko nor a foreign citizenship falls under st. 2
nowhere, so st. 1 alone decides. -/
theorem no_collision_plain_resident (s : Employee) (h₁ : s.returneeRsBd = false) (h₂ : s.residenceInRsBd = false)
    (h₃ : s.foreignNational = false) : ¬ Collide byResidence bySeat s := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  rcases h with ⟨h | h, _⟩ | h
  · rw [h₁] at h; exact Bool.noConfusion h
  · rw [h₂] at h; exact Bool.noConfusion h
  · rw [h₃] at h; exact Bool.noConfusion h

end BihLaw.Findings.Bih0599
