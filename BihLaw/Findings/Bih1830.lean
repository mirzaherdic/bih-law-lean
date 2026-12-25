import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1830: national composition of the employees of the Federal Ministry of Internal Affairs and the Police Administration: by the last census (Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine čl. 11) vs proportional representation in the ministries of the Government of the Federation by the 1991 census until Annex 7 is fully implemented (Ustav Federacije Bosne i Hercegovine čl. IX.11a, IX.7)

Formalized in MH-1342; the federal counterpart of BIH-0390 (Unsko-sanski) and BIH-0748 (Bosansko-podrinjski). Čl. V.1
tač. c, used there, binds the cantons only; here the norm is čl. IX.11a, with čl. IX.7.

Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine (ZUP; Službene novine Federacije BiH 81/14, not amended; in
force 11. 10. 2014), čl. 11: 'Struktura uposlenika Federalnog ministarstva i Uprave policije odražava nacionalnu
strukturu stanovništva prema posljednjem važećem popisu stanovništva u Bosni i Hercegovini.' čl. 2: 'Uprava policije je
federalna uprava u sastavu Federalnog ministarstva, …'.

Ustav Federacije Bosne i Hercegovine (Službene novine Federacije BiH 1/94 … 88/08, amendments I–CIX), čl. IX.11a:
'Konstitutivni narodi i grupa Ostalih će biti proporcionalno zastupljeni u javnim institucijama u Federaciji BiH. Kao
ustavni princip, takva proporcionalna zastupljenost će se bazirati na popisu iz 1991. godine, dok se Aneks 7. u
potpunosti ne provede, u skladu sa Zakonom o državnoj službi Bosne i Hercegovine. Ovaj opći princip će se precizirati
entitetskim zakonima. Entitetski zakoni će utvrditi konkretne rokove i reguliraće pomenuti princip, u skladu sa
regionalnom etničkom strukturom entiteta i kantona. Javne institucije u smislu ovog člana su ministarstva u Vladi
Federacije BiH i vladama kantona, …'. čl. IX.7: 'Objavljeni rezultati popisa stanovništva iz 1991. godine na
odgovarajući način će se koristiti za sva izračunavanja koja zahtijevaju demografske podatke dok se Aneks 7. u
potpunosti ne provede.' Amendment CXXVIII (79/22, correction 80/22) makes that st. (1) and adds st. (2): 'Izuzetno od
odredbe stava (1) ovog člana, objavljeni rezultati posljednjeg popisa stanovništva u Bosni i Hercegovini koristit će se
za izračunavanja koja zahtijevaju demografske podatke a potrebna su za izbor delegata u Dom naroda.'

Modelling choices.
* Situation: one constituent people (or the Others), its share of the population in the published 1991 census and in the
  last census (per mille), and whether the calculation serves the election of the House of Peoples.
* Conduct: the target share (per mille) of that people among the employees of the Ministry, the Police Administration
  included (it is 'u sastavu Federalnog ministarstva', čl. 2, so 'ministarstva u Vladi Federacije BiH' covers the same
  employees as ZUP čl. 11).
* 'odražava nacionalnu strukturu stanovništva' and 'proporcionalno zastupljeni' are read alike: the composition matches
  the census shares; 'nacionalna struktura' is that of the constituent peoples and the Others.
* 'posljednjem važećem popisu' is the last census held. 'Važećem' could be argued to mean the census the Constitution
  declares applicable; the words name the last one, and Amendment CXXVIII sets 'posljednji popis' against that of 1991.
* 'Ovaj opći princip će se precizirati entitetskim zakonima' is not a yielding clause: a law may make the principle
  precise (time limits, the regional ethnic structure), not replace its census, which the same article fixes 'kao ustavni
  princip' until Annex 7 is implemented. ZUP čl. 11 does not present itself as such a law. The Zakon o državnoj službi u
  Federaciji Bosne i Hercegovine čl. 2 st. 2 repeats the 1991 census.
* Open term: 'dok se Aneks 7. u potpunosti ne provede'. The Constitution names no body that determines it; the theorem
  takes its not being implemented as a hypothesis (`Determined`).
* The census figures are not in corpus/: the witness uses illustrative shares, and `conflict_of_shares_ne` proves the
  conflict for any people whose two shares differ.
* Priority: a law against the constitution of the same legal order, neither yields: the constitution is the norm to apply
  (`prevails`), which does not settle the collision (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih1830

/-- Setting the composition of the staff of the Federal Ministry of Internal Affairs, for one people. -/
structure Staffing where
  /-- The people's share of the population in the published 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census in Bosnia and Herzegovina, per mille. -/
  shareLast : Nat
  /-- The calculation is needed for electing delegates to the House of Peoples (Amendment CXXVIII). -/
  forHouseOfPeoples : Bool
  deriving Repr

def zupSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 81/14",
    article := "čl. 11" }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94 … 88/08 (amendments I–CIX), 79/22, 80/22",
    article := article }

/-- Annex 7 not yet fully implemented (čl. IX.11a, IX.7). -/
def annex7Pending : OpenTerm Staffing :=
  { term := "dok se Aneks 7. u potpunosti ne provede",
    source := constitutionSource "čl. IX.11a"
    decidedBy := "not named by the Constitution; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution gives no criterion or body for when Annex 7 is fully implemented" }

/-- ZUP čl. 11: 'Struktura uposlenika Federalnog ministarstva i Uprave policije odražava nacionalnu strukturu
stanovništva prema posljednjem važećem popisu stanovništva u Bosni i Hercegovini.'

Conditions encoded: the employees of the Ministry with its Police Administration (every situation). Compliant: the
people's share among them is its share in the last census. -/
def lastCensus : Norm Staffing Nat :=
  { source := zupSource
    enacted := 20141011
    scope := fun _ => True
    deontic := .duty fun s target => target = s.shareLast }

/-- Ustav FBiH čl. IX.11a: 'Konstitutivni narodi i grupa Ostalih će biti proporcionalno zastupljeni u javnim
institucijama u Federaciji BiH. Kao ustavni princip, takva proporcionalna zastupljenost će se bazirati na popisu iz
1991. godine, dok se Aneks 7. u potpunosti ne provede, … Javne institucije u smislu ovog člana su ministarstva u Vladi
Federacije BiH …'.

Conditions encoded: a ministry in the Government of the Federation (every situation of the type), Annex 7 not fully
implemented (open term). Compliant: the people's share among the employees is its share in the 1991 census. -/
def census1991 : Norm Staffing Nat :=
  { source := constitutionSource "čl. IX.11a"
    scope := fun s => annex7Pending.Holds s
    deontic := .duty fun s target => target = s.share1991 }

/-- Ustav FBiH čl. IX.7 st. 1: 'Objavljeni rezultati popisa stanovništva iz 1991. godine na odgovarajući način će se
koristiti za sva izračunavanja koja zahtijevaju demografske podatke dok se Aneks 7. u potpunosti ne provede.'

Conditions encoded: any calculation that needs demographic data (a target share is one), Annex 7 not fully implemented.
Exception: st. 2 (Amendment CXXVIII), 'za izbor delegata u Dom naroda'. -/
def census1991AllCalculations : Norm Staffing Nat :=
  { source := constitutionSource "čl. IX.7 st. 1"
    scope := fun s => annex7Pending.Holds s
    exceptions := [{ source := constitutionSource "čl. IX.7 st. 2 (Amandman CXXVIII)",
                     holds := fun s => s.forHouseOfPeoples = true }]
    deontic := .duty fun s target => target = s.share1991 }

/-- Wherever the two shares differ and Annex 7 is not fully implemented, the norms collide genuinely: no target matches
both shares, and a law and a constitution with no yielding clause are not settled. -/
theorem conflict_of_shares_ne (s : Staffing) (hne : s.share1991 ≠ s.shareLast)
    (h : Determined [annex7Pending] s) : GenuineConflictAt lastCensus census1991 s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl (h annex7Pending (List.Mem.head _)),
      fun c ⟨h1, h2⟩ => hne (by simp only at h1 h2; rw [← h2, h1])⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Witness (illustrative shares, not census figures): a people with 300 per mille of the population in the 1991 census
and 50 per mille in the last one. -/
def witness : Staffing := { share1991 := 300, shareLast := 50, forHouseOfPeoples := false }

/-- The witness in words: the Federal Ministry of Internal Affairs fills posts while Annex 7 is not fully implemented, and
one people's share of the population differs between the two censuses. ZUP čl. 11 governs the composition of its
employees and asks for the share of the last census; the Ministry is a ministry in the Government of the Federation, and
čl. IX.11a asks for the share of 1991. -/
theorem conflict (h : Determined [annex7Pending] witness) : GenuineConflict lastCensus census1991 :=
  ⟨witness, conflict_of_shares_ne witness (by decide) h⟩

/-- The same with čl. IX.7: setting the share is a calculation that needs demographic data and does not serve the election
of the House of Peoples. -/
theorem conflict_IX7 (h : Determined [annex7Pending] witness) :
    GenuineConflict lastCensus census1991AllCalculations := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, ⟨h annex7Pending (List.Mem.head _), ?_⟩, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [census1991AllCalculations, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion
  · intro c ⟨h1, h2⟩
    exact absurd (h1.symm.trans h2) (by decide)

/-- The Constitution is the norm to apply; that decides which norm governs but does not settle the collision (`superior`
does not reconcile). -/
theorem prevails (h : Determined [annex7Pending] witness) : Prevails census1991 lastCensus witness :=
  (superior_beats_posterior (a := census1991) (b := lastCensus) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl (h annex7Pending (List.Mem.head _)))
    (Norm.applies_of_no_exceptions rfl trivial)).2

/-- Control: a people whose share is the same in both censuses: one target meets both norms. -/
theorem no_collision_equal_shares (s : Staffing) (h : s.share1991 = s.shareLast) :
    ¬ Collide lastCensus census1991 s :=
  fun ⟨_, _, hc⟩ => hc s.shareLast ⟨rfl, h.symm⟩

end BihLaw.Findings.Bih1830
