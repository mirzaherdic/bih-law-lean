import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0390: national composition of the employees of the USK Ministry of Internal Affairs (with its Police Administration): by the last census (Zakon o unutrašnjim poslovima Unsko-sanskog kantona čl. 5) vs proportional representation in the ministries of a canton by the 1991 census until Annex 7 is fully implemented (Ustav Federacije Bosne i Hercegovine čl. V.1 tač. c)

Formalized in MH-646.

Zakon o unutrašnjim poslovima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24; čl. 3
and 5 not amended), čl. 5: 'Sastav zaposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu
stanovništva na teritoriji koju obuhvata Kanton, prema posljednjem popisu stanovništva u Bosni i Hercegovini.' čl. 3
st. 1: 'Uprava policije je kantonalna uprava u sastavu Ministarstva, …'. čl. 2 st. 2: the Ministry's work rests on the
Constitution of the Federation, among others.

Ustav Federacije Bosne i Hercegovine (Službene novine Federacije BiH 1/94 … 88/08, amendments I–CIX), čl. V.1: 'U
izvršavanju svojih nadležnosti utvrđenih u članovima III. 2. i 4. svaki kanton će: a) … djelovat će u skladu sa ovim
ustavom; … c) osigurati da konstitutivni narodi i pripadnici grupe Ostalih budu proporcionalno zastupljeni u
ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do
potpune provedbe Aneksa 7.' čl. IX.11a: proportional representation in public institutions, which are 'ministarstva u
Vladi Federacije BiH i vladama kantona, …', 'Kao ustavni princip, … će se bazirati na popisu iz 1991. godine, dok se
Aneks 7. u potpunosti ne provede'. čl. IX.7: 'Objavljeni rezultati popisa stanovništva iz 1991. godine na odgovarajući
način će se koristiti za sva izračunavanja koja zahtijevaju demografske podatke dok se Aneks 7. u potpunosti ne
provede.' Amendment CXXVIII (Službene novine Federacije BiH 79/22, correction 80/22) adds to čl. IX.7: 'Izuzetno od
odredbe stava (1) ovog člana, objavljeni rezultati posljednjeg popisa stanovništva u Bosni i Hercegovini koristit će se
za izračunavanja koja zahtijevaju demografske podatke a potrebna su za izbor delegata u Dom naroda.' – an exception
for the House of Peoples only, which keeps the 1991 base elsewhere.

Modelling choices.
* Situation: one constituent people (or the Others), its share of the population of the canton's territory in the
  published 1991 census and in the last census (per mille), and the open term on Annex 7.
* Conduct: the target share (per mille) of that people among the employees of the Ministry, the Police Administration
  included (it is 'u sastavu Ministarstva', čl. 3 st. 1, so the Constitution's 'ministarstva kantona' covers the same
  employees as čl. 5).
* 'odražava nacionalnu strukturu stanovništva' and 'proporcionalno zastupljeni' are read alike: the composition matches
  the census shares; 'nacionalna struktura' is read as the constituent peoples and the Others.
* Open term: 'do potpune provedbe Aneksa 7.' (čl. V.1 tač. c; 'dok se Aneks 7. u potpunosti ne provede', čl. IX.7,
  IX.11a). The Constitution names no body that determines when Annex 7 is fully implemented; the theorem takes its
  not being implemented as a hypothesis (`Determined`). Amendment CXXVIII (2022), which departs from the 1991 base only
  for the House of Peoples, supports it.
* The census figures are not legal texts and are not in corpus/: the witness uses illustrative shares, and
  `conflict_of_shares_ne` proves the conflict for any people whose two shares differ.
* Priority: a cantonal law against the Constitution of the Federation: two legal orders, neither yields, so nothing
  settles the collision (`unsettled_of_order_ne`). The Constitution binds the canton by čl. V.1 tač. a ('djelovat će u
  skladu sa ovim ustavom'), encoded as `outranks` for cantonal norms: it is the norm to apply (`prevails`), which does
  not make the collision less of a defect.
-/

namespace BihLaw.Findings.Bih0390

/-- Filling posts in the USK Ministry of Internal Affairs, for one people of the canton. -/
structure Staffing where
  /-- The people's share of the population of the canton's territory in the published 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census in Bosnia and Herzegovina, per mille. -/
  shareLast : Nat
  deriving Repr

def zupSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24",
    article := article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94 … 88/08 (amendments I–CIX)",
    article := article }

/-- Annex 7 not yet fully implemented (čl. V.1 tač. c, IX.7, IX.11a). -/
def annex7Pending : OpenTerm Staffing :=
  { term := "do potpune provedbe Aneksa 7.",
    source := constitutionSource "čl. V.1 tač. c"
    decidedBy := "not named by the Constitution; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution gives no criterion or body for when Annex 7 is fully implemented" }

/-- ZUP čl. 5: 'Sastav zaposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu stanovništva na teritoriji
koju obuhvata Kanton, prema posljednjem popisu stanovništva u Bosni i Hercegovini.'

Conditions encoded: the employees of the Ministry with its Police Administration (every situation). Compliant: the
people's share among them is its share in the last census. -/
def lastCensus : Norm Staffing Nat :=
  { source := zupSource "čl. 5"
    enacted := 20160909
    scope := fun _ => True
    deontic := .duty fun s target => target = s.shareLast }

/-- Ustav FBiH čl. V.1 tač. c: 'svaki kanton će: … c) osigurati da konstitutivni narodi i pripadnici grupe Ostalih budu
proporcionalno zastupljeni u ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa popisom
stanovništva iz 1991. godine do potpune provedbe Aneksa 7.' Priority over cantonal norms: čl. V.1 tač. a ('djelovat će
u skladu sa ovim ustavom').

Conditions encoded: a ministry of the canton (every situation of the type), Annex 7 not fully implemented (open term).
Compliant: the people's share among the employees is its share in the 1991 census. -/
def census1991 : Norm Staffing Nat :=
  { source := constitutionSource "čl. V.1 tač. c"
    scope := fun s => annex7Pending.Holds s
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun s target => target = s.share1991 }

/-- Wherever the two shares differ and Annex 7 is not fully implemented, the norms collide genuinely: no target
matches both shares, and two legal orders with no yielding clause are not settled. -/
theorem conflict_of_shares_ne (s : Staffing) (hne : s.share1991 ≠ s.shareLast)
    (h : Determined [annex7Pending] s) : GenuineConflictAt lastCensus census1991 s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl (h annex7Pending (List.Mem.head _)),
      fun c ⟨h1, h2⟩ => hne (by simp only at h1 h2; rw [← h2, h1])⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Witness (illustrative shares, not census figures): a people with 300 per mille of the canton's population in the
1991 census and 50 per mille in the last one; the Ministry fills posts while Annex 7 is not fully implemented. -/
def witness : Staffing := { share1991 := 300, shareLast := 50 }

/-- The conflict in the witness. -/
theorem conflict (h : Determined [annex7Pending] witness) : GenuineConflict lastCensus census1991 :=
  ⟨witness, conflict_of_shares_ne witness (by decide) h⟩

/-- The Constitution is the norm to apply (čl. V.1 tač. a); it decides which norm governs but does not settle the
collision (`superior` does not reconcile). -/
theorem prevails (h : Determined [annex7Pending] witness) : Prevails census1991 lastCensus witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (h annex7Pending (List.Mem.head _)),
    Norm.applies_of_no_exceptions rfl trivial,
    ⟨.superior, Or.inr (Or.inr ⟨"Unsko-sanski", rfl⟩), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact Jurisdiction.noConfusion h.2.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion h
    · exact Jurisdiction.noConfusion h
    · exact h

/-- Control: a people whose share is the same in both censuses: one target meets both norms. -/
theorem no_collision_equal_shares : ¬ Collide lastCensus census1991 { share1991 := 50, shareLast := 50 } := by
  intro ⟨_, _, h⟩
  exact h 50 ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0390
