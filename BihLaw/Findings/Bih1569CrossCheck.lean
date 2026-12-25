import BihLaw.Defeasible

/-!
# BIH-1569, cross-check (MH-1434)

National composition of the civil servants of the ministries and municipal bodies of Zapadnohercegovački kanton:
the last census (ŽZH Zakon o državnim službenicima čl. 2 st. 1) against the census of 1991 until Annex 7 is fully
implemented (Ustav FBiH čl. IX.11a, V.1 tač. c, VI.1 tač. c, IX.7; Ustav ŽZH čl. 85b, 85). Written from the articles
alone, before the first formalization was opened.

The two rules count different people. The law counts civil servants; the constitutions speak of the representation in
the institution, which also has employees (namještenici) and elected or appointed members. The law can also be read as
counting the civil servants of all cantonal bodies together, some of which are no ministry. So the staffing here has
three parts: civil servants both rules count, people only the law counts, people only the constitutions count.
-/

namespace BihLaw.Findings.Bih1569CrossCheck

/-- Ustav FBiH čl. IX.11a: 'Konstitutivni narodi i grupa Ostalih'. -/
inductive Narod where
  | hrvati | bosnjaci | srbi | ostali
  deriving DecidableEq

/-- Numbers of persons by people. -/
abbrev Broj := Narod → Nat

def Broj.ukupno (b : Broj) : Nat := b .hrvati + b .bosnjaci + b .srbi + b .ostali

inductive Tijelo where
  /-- 'ministarstva u … vladama kantona' -/
  | kantonalnoMinistarstvo
  /-- 'općinski organi vlasti' -/
  | opcinskiOrgan
  /-- a cantonal administration or administrative organisation that is no ministry, or a body of a city -/
  | drugoTijelo
  deriving DecidableEq

structure Situacija where
  tijelo : Tijelo
  /-- the body belongs to Zapadnohercegovački kanton, its cities or its municipalities -/
  uZZH : Bool
  /-- a body of the state service ('tijelo državne službe', law čl. 1 st. 1) -/
  drzavnaSluzba : Bool
  /-- posts of police officers, whom the law does not cover (čl. 5, 'ne primjenjuje na pripadnike policije') -/
  policija : Bool
  /-- population of the reference area by the census of 1991 -/
  popis1991 : Broj
  /-- population of the same area by the last census -/
  posljednjiPopis : Broj
  /-- civil servants counted by both rules -/
  sluzbenika : Nat
  /-- civil servants only the law counts (bodies outside čl. IX.11a, if the law counts all bodies together) -/
  samoZakon : Nat
  /-- members and employees of the institution who are no civil servants -/
  samoUstav : Nat

/-- A staffing: the national composition of each of the three parts. -/
structure Sastav where
  sluzbenici : Broj
  samoZakon : Broj
  samoUstav : Broj

/-- The staffing fills exactly the posts there are. -/
def Popunjen (s : Situacija) (c : Sastav) : Prop :=
  c.sluzbenici.ukupno = s.sluzbenika ∧ c.samoZakon.ukupno = s.samoZakon ∧ c.samoUstav.ukupno = s.samoUstav

/-- `broj`, out of `n` persons, reflects the population `p` within `m` percentage points for every people
(|broj/n - p/total| ≤ m/100, without division). -/
def Odrazava (m : Nat) (broj : Broj) (n : Nat) (p : Broj) : Prop :=
  ∀ g, 100 * broj g * p.ukupno ≤ (100 * p g + m * p.ukupno) * n ∧
    100 * p g * n ≤ (100 * broj g + m * n) * p.ukupno

/-- 'do potpune provedbe Aneksa 7.': no article gives a criterion or names a body. The term holds while Annex 7 is
not yet fully implemented. -/
def aneks7 : OpenTerm Situacija :=
  { term := "do potpune provedbe Aneksa 7."
    source :=
      { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 1/94 to 88/08, 79/22", article := "čl. V.1 tač. c, VI.1 tač. c, IX.11a, IX.7" }
    decidedBy := "not named by the Constitution; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution gives no criterion for when Annex 7 is fully implemented" }

/-- ŽZH Zakon o državnim službenicima čl. 2 st. 1: 'Struktura državnih službenika u tijelima državne službe Županije,
gradova i općina okvirno odražava nacionalnu strukturu stanovništva, prema posljednjem popisu stanovništva.'
Bodies: čl. 1 st. 1; police excluded: čl. 5. 'Okvirno' sets no figure: `m` is the departure, in percentage points,
that the Government, which supervises the composition (st. 2), would accept. -/
def zakon (m : Nat) : Norm Situacija Sastav :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law
        act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
        gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13"
        article := "čl. 2 st. 1" }
    enacted := 20081118
    scope := fun s => s.uZZH = true ∧ s.drzavnaSluzba = true
    exceptions :=
      [{ source :=
          { jurisdiction := .canton "Zapadnohercegovački", rank := .law
            act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
            gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13"
            article := "čl. 5 (police)" }
         holds := fun s => s.policija = true }]
    deontic := .duty fun s c => Popunjen s c ∧
      Odrazava m (fun g => c.sluzbenici g + c.samoZakon g) (s.sluzbenika + s.samoZakon) s.posljednjiPopis }

/-- What the constitutions ask: the institution's members proportional by the 1991 census, within `k` points. -/
def po1991 (k : Nat) (s : Situacija) (c : Sastav) : Prop :=
  Popunjen s c ∧ Odrazava k (fun g => c.sluzbenici g + c.samoUstav g) (s.sluzbenika + s.samoUstav) s.popis1991

/-- Ustav FBiH čl. IX.11a: 'proporcionalno zastupljeni u javnim institucijama … će se bazirati na popisu iz 1991.
godine, dok se Aneks 7. u potpunosti ne provede'; the institutions: 'ministarstva u … vladama kantona, općinski
organi vlasti'. The same in čl. V.1 tač. c (cantonal ministries) and VI.1 tač. c (municipal bodies), and the same
census for all calculations in čl. IX.7, whose exception (Amandman CXXVIII) is only for electing delegates to the
House of Peoples. `k` allows for rounding to whole persons. -/
def ustavFBiH (k : Nat) : Norm Situacija Sastav :=
  { source := aneks7.source
    scope := fun s => (s.tijelo = .kantonalnoMinistarstvo ∨ s.tijelo = .opcinskiOrgan) ∧ aneks7.Holds s
    deontic := .duty (po1991 k) }

/-- Ustav ŽZH čl. 85b: 'razmjerno zastupljeni u općinskim tijelima vlasti. Takva zastupljenost odražavat će popis
pučanstva iz 1991. do potpune provedbe Aneksa 7.'; čl. 85 prescribes the 1991 results for calculations. -/
def ustavZZH (k : Nat) : Norm Situacija Sastav :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution
        act := "Ustav Županije Zapadnohercegovačke"
        gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
        article := "čl. 85b, 85" }
    scope := fun s => s.uZZH = true ∧ s.tijelo = .opcinskiOrgan ∧ aneks7.Holds s
    deontic := .duty (po1991 k) }

def stanovnistvo (h b s o : Nat) : Broj
  | .hrvati => h | .bosnjaci => b | .srbi => s | .ostali => o

/-- An illustrative body of 20 civil servants, one more person only the law counts and one only the constitutions
count, where the Bosniak share is 40 % by the census of 1991 and 5 % by the last. The figures are not census data. -/
def svjedok (t : Tijelo) : Situacija :=
  { tijelo := t, uZZH := true, drzavnaSluzba := true, policija := false
    popis1991 := stanovnistvo 60 40 0 0, posljednjiPopis := stanovnistvo 95 5 0 0
    sluzbenika := 20, samoZakon := 1, samoUstav := 1 }

theorem sudar (t : Tijelo) (m k : Nat) (h : m + k ≤ 30) (c : Sastav) :
    ¬ ((Popunjen (svjedok t) c ∧ Odrazava m (fun g => c.sluzbenici g + c.samoZakon g)
          ((svjedok t).sluzbenika + (svjedok t).samoZakon) (svjedok t).posljednjiPopis) ∧
        po1991 k (svjedok t) c) := by
  intro ⟨⟨_, ha⟩, ⟨⟨_, _, hu⟩, hb⟩⟩
  have h1 := (ha .bosnjaci).1
  have h2 := (hb .bosnjaci).2
  simp only [svjedok, stanovnistvo, Broj.ukupno] at h1 h2 hu
  omega

theorem zakon_vazi (m : Nat) (t : Tijelo) : (zakon m).applies (svjedok t) := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [zakon, List.mem_singleton] at he
  subst he
  simp [svjedok]

/-- Law against the Constitution of the Federation. Witness: a cantonal ministry (and, `conflict_opcina`, a municipal
body) with 20 civil servants where the share of one people fell from 40 % to 5 % between the censuses, while Annex 7
is not fully implemented. It is a body of the state service of the canton (law čl. 1, 2) and a public institution of
čl. IX.11a. No staffing meets both, for every pair of tolerances that add up to at most 30 points. -/
theorem conflict (m k : Nat) (h : m + k ≤ 30) (hA : Determined [aneks7] (svjedok .kantonalnoMinistarstvo)) :
    GenuineConflict (zakon m) (ustavFBiH k) :=
  ⟨svjedok .kantonalnoMinistarstvo,
    ⟨zakon_vazi m _, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, hA _ (List.mem_singleton.2 rfl)⟩,
      sudar _ m k h⟩,
    unsettled_of_order_ne (by simp [zakon, ustavFBiH, aneks7]) (fun h => h) (fun h => h)⟩

theorem conflict_opcina (m k : Nat) (h : m + k ≤ 30) (hA : Determined [aneks7] (svjedok .opcinskiOrgan)) :
    GenuineConflict (zakon m) (ustavFBiH k) :=
  ⟨svjedok .opcinskiOrgan,
    ⟨zakon_vazi m _, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, hA _ (List.mem_singleton.2 rfl)⟩,
      sudar _ m k h⟩,
    unsettled_of_order_ne (by simp [zakon, ustavFBiH, aneks7]) (fun h => h) (fun h => h)⟩

/-- Law against the canton's own Constitution, for municipal bodies (čl. 85b): different ranks, so not settled. -/
theorem conflict_ustavZZH (m k : Nat) (h : m + k ≤ 30) (hA : Determined [aneks7] (svjedok .opcinskiOrgan)) :
    GenuineConflict (zakon m) (ustavZZH k) :=
  ⟨svjedok .opcinskiOrgan,
    ⟨zakon_vazi m _, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hA _ (List.mem_singleton.2 rfl)⟩,
      sudar _ m k h⟩,
    unsettled_of_rank_ne (by simp [zakon, ustavZZH]) (fun h => h) (fun h => h)⟩

/-- Control: each rule alone can be met in the witness, within 5 points. -/
theorem svaka_sama_ispunjiva (t : Tijelo) :
    (∃ c, Popunjen (svjedok t) c ∧ Odrazava 5 (fun g => c.sluzbenici g + c.samoZakon g) 21
        (svjedok t).posljednjiPopis) ∧ ∃ c, po1991 5 (svjedok t) c := by
  refine ⟨⟨⟨stanovnistvo 19 1 0 0, stanovnistvo 1 0 0 0, stanovnistvo 1 0 0 0⟩, ?_, ?_⟩,
    ⟨⟨stanovnistvo 12 8 0 0, stanovnistvo 1 0 0 0, stanovnistvo 1 0 0 0⟩, ?_, ?_⟩⟩
  · exact ⟨rfl, rfl, rfl⟩
  · intro g
    cases g <;> simp only [svjedok, stanovnistvo, Broj.ukupno] <;> omega
  · exact ⟨rfl, rfl, rfl⟩
  · intro g
    cases g <;> simp only [svjedok, stanovnistvo, Broj.ukupno] <;> omega

/-- Control: where both censuses give the same shares and both rules count the same people, whatever meets the
constitutional rule within `m` points meets the law too. The conflict needs an area whose composition changed. -/
theorem bez_sudara_ako_isti (m : Nat) (s : Situacija) (c : Sastav) (hp : s.posljednjiPopis = s.popis1991)
    (hz : s.samoZakon = s.samoUstav) (hc : c.samoZakon = c.samoUstav) (h : po1991 m s c) :
    Popunjen s c ∧ Odrazava m (fun g => c.sluzbenici g + c.samoZakon g) (s.sluzbenika + s.samoZakon)
      s.posljednjiPopis := by
  rw [hp, hz, hc]
  exact ⟨h.1, h.2⟩

end BihLaw.Findings.Bih1569CrossCheck
