import BihLaw.Defeasible

/-!
# BIH-1600, cross-check (MH-1474)

Written from the claim and the corpus text, before the first module was opened.

* Zakon o obrtu i srodnim djelatnostima u FBiH (75/21) čl. 79 st. 2: 'Za ponovljene prekršaje iz stava (1) ovog člana
  obrtniku, odnosno licu koje obavlja srodnu djelatnost izreći će se zaštitna mjera zabrane obavljanja obrta, odnosno
  srodne djelatnosti u trajanju od tri do šest mjeseci.'
* Zakon o prekršajima (63/14, 19/25) čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva,
  djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost i ako sud utvrdi da bi
  dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u
  budućnosti. Zabrana kažnjenoj osobi da obavlja određene poslove može se izreći u trajanju od tri mjeseca do jedne godine,
  računajući od pravomoćnosti rješenja.'
* The same law čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se
  ovaj zakon.' Čl. 28 st. 2 tač. 2 names the measure 'zabrana vršenja poziva, djelatnosti ili dužnosti', so a ban on a craft
  is that measure and none of the additional kinds of st. 3.

Both laws are federal. The crafts law is later (in force 30. 9. 2021 against 14. 8. 2014); the clause of čl. 113 st. 2 gives
the misdemeanour law priority. The rules point opposite ways.
-/

namespace BihLaw.Findings.Bih1600CrossCheck

open BihLaw

/-- A defendant found responsible for a misdemeanour, before the court. -/
structure Case where
  /-- A natural person. -/
  naturalPerson : Bool
  /-- A craftsman or a person performing a related activity ('obrtnik ili lice koje obavlja srodnu djelatnost'). -/
  craftsman : Bool
  /-- The misdemeanour is one of čl. 79 st. 1 of the crafts law. -/
  underArt79 : Bool
  /-- It is a repeated one ('ponovljeni prekršaji'). -/
  repeated : Bool
  /-- It was committed in performing the activity ('vršeći takav … djelatnost'). -/
  inActivity : Bool
  deriving DecidableEq, Repr

/-- The court's decision on the ban: `none`, or its length in months. -/
abbrev Ban := Option Nat

def craftsLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 75/21", article := "čl. 79 st. 2" }

def misdemeanourLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 32 st. 3" }

/-- The court's finding on which čl. 32 st. 3 makes a ban depend. -/
def danger : OpenTerm Case :=
  { term := "moglo rezultirati počinjenjem prekršaja u budućnosti"
    source := misdemeanourLaw
    decidedBy := "sud"
    why := "a forecast the court makes from all the circumstances of the case" }

/-- Čl. 79 st. 2. Conditions: a craftsman or a person performing a related activity (always a natural person: čl. 2 tač. b
and f), a repeated misdemeanour of st. 1. 'Izreći će se': a ban of three to six months. -/
def mustBan : Norm Case Ban :=
  { source := craftsLaw
    enacted := 20210930
    scope := fun s => s.naturalPerson = true ∧ s.craftsman = true ∧ s.underArt79 = true ∧ s.repeated = true
    deontic := .duty fun _ c => ∃ m, c = some m ∧ 3 ≤ m ∧ m ≤ 6 }

/-- Čl. 113 st. 2: the clause names the other laws in the Federation of the same order and rank. -/
def OtherLaw (src : Source) : Prop :=
  src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"

/-- Čl. 32 st. 3. Conditions: a natural person who committed the misdemeanour in performing the activity. 'Može': the court
may leave the ban out, and may impose one of three months to a year if it finds the danger. -/
def mayBan : Norm Case Ban :=
  { source := misdemeanourLaw
    enacted := 20140814
    scope := fun s => s.naturalPerson = true ∧ s.inActivity = true
    overrides := OtherLaw
    deontic := .permission fun s c => c = none ∨ ∃ m, c = some m ∧ danger.Holds s ∧ 3 ≤ m ∧ m ≤ 12 }

theorem later : PrevailsBy .posterior mustBan mayBan := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [mustBan, mayBan, craftsLaw, misdemeanourLaw]

theorem clause : PrevailsBy .express mayBan mustBan :=
  Or.inr ⟨by simp [mayBan, mustBan, OtherLaw, craftsLaw], rfl, rfl⟩

/-- The later law and the clause point opposite ways, so neither norm is settled over the other. -/
theorem unsettled : ¬ Settled mustBan mayBan ∧ ¬ Settled mayBan mustBan :=
  ⟨fun h => h.2 .express clause, fun h => h.2 .posterior later⟩

/-- A craftsman who again performed an activity not covered by the decision (čl. 79 st. 1 tač. f). -/
def witness : Case := ⟨true, true, true, true, true⟩

/-- They collide in every case both govern: the court may leave the ban out under the one and may not under the other. -/
theorem collide_of_both (s : Case) (ha : mustBan.scope s) (hb : mayBan.scope s) : Collide mustBan mayBan s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, none, Or.inl rfl, by simp⟩

/-- Witness: a craftsman is found responsible for a second time for performing an activity outside the decision. The court
imposes no ban. Čl. 32 st. 3 leaves that to it (and forbids the ban where it finds no danger); čl. 79 st. 2 requires the
ban. No determination of the danger is needed. -/
theorem conflict : GenuineConflict mustBan mayBan :=
  ⟨witness, collide_of_both witness (by simp [mustBan, witness]) (by simp [mayBan, witness]), unsettled⟩

/-- The other difference: where the court finds the danger, čl. 32 st. 3 lets it ban for nine months, čl. 79 st. 2 for at
most six. This one rests on the court's finding. -/
theorem longer_ban (h : danger.Holds witness) :
    (∃ m, some 9 = some m ∧ danger.Holds witness ∧ 3 ≤ m ∧ m ≤ 12) ∧ ¬ ∃ m, some 9 = some m ∧ 3 ≤ m ∧ m ≤ 6 :=
  ⟨⟨9, rfl, h, by decide, by decide⟩, by simp⟩

/-- Without čl. 113 st. 2 the later crafts law would simply prevail: the clause is what keeps the pair open. -/
theorem settled_without_clause (hs : ¬ MoreSpecific mayBan mustBan) :
    Settled mustBan { mayBan with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, later⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hs hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by simp [mustBan, mayBan])
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [mustBan, mayBan, craftsLaw, misdemeanourLaw, Rank.Above])
    · exact absurd h (by simp [mayBan, misdemeanourLaw])
    · exact h

/-- And čl. 32 st. 3 is not the narrower norm: it reaches any natural person's misdemeanour in any activity. -/
theorem mayBan_not_special : ¬ MoreSpecific mayBan mustBan :=
  not_moreSpecific_of (t := ⟨true, false, false, false, true⟩) (by simp [mayBan]) (by simp [mustBan])

end BihLaw.Findings.Bih1600CrossCheck
