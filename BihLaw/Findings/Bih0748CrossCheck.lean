import BihLaw.Defeasible

/-!
# BIH-0748, second formalization (MH-1127): the census the staff of the BPK Ministry of Internal Affairs is measured by

Written without sight of the first module. Texts read in `corpus/`: Zakon o unutrašnjim poslovima Bosansko-podrinjskog
kantona Goražde (ZUP; Službene novine Bosansko-podrinjskog kantona Goražde 6/15) čl. 1–14, 63, 64, 83–86; Zakon o
policijskim službenicima Bosansko-podrinjskog kantona Goražde (ZPS; 13/19, 7/20, 2/21, 11/21) čl. 1–8, 146–148; Ustav
Federacije Bosne i Hercegovine čl. III.1–III.4, IV.C.10, IV.C.12, V.1–V.4, V.8, IX.5, IX.7, IX.11a–IX.11f; Amandman
CXXVIII and the preamble of its Decision (79/22); on the reading, Zakon o državnoj službi u Federaciji Bosne i
Hercegovine čl. 2, Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine čl. 4 and Zakon o
državnoj službi u Bosansko-podrinjskom kantonu Goražde čl. 3.

**The canton's laws.**
* ZUP čl. 4: "Sastav uposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu stanovništva na teritoriji
  kantona, prema posljednjem važećem popisu stanovništva u BiH."
* ZPS čl. 4 st. 1: "Struktura policijskih službenika u Upravi policije odražava nacionalni sastav stanovništva na
  teritoriji koju obuhvata Kanton prema posljednjem važećem popisu stanovništva u Bosni i Hercegovini."

**The Constitution of the Federation.**
* Čl. V.1: "U izvršavanju svojih nadležnosti utvrđenih u članovima III. 2. i 4. svaki kanton će: … c) osigurati da
  konstitutivni narodi i pripadnici grupe Ostalih budu proporcionalno zastupljeni u ministarstvima kantona. Takva
  proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do potpune provedbe Aneksa 7."
* Čl. IX.11a: "Kao ustavni princip, takva proporcionalna zastupljenost će se bazirati na popisu iz 1991. godine, dok se
  Aneks 7. u potpunosti ne provede …"
* Čl. IX.7: "Objavljeni rezultati popisa stanovništva iz 1991. godine na odgovarajući način će se koristiti za sva
  izračunavanja koja zahtijevaju demografske podatke dok se Aneks 7. u potpunosti ne provede."

**What the pair is about.** Both sides want the staff to mirror the population; they name different censuses to measure
it by. The conduct is therefore the census used (its year). `composition_conflict` states the same clash for the
composition itself, for whatever margin 'odražava' and 'proporcionalno' leave.

**The reading that would remove the conflict** is that 'posljednji važeći popis' means the 1991 census, as the one the
Constitution keeps in use. It is not adopted: the words are 'posljednji' (last); the Constitution itself uses 'posljednji
popis' as something other than the 1991 census (čl. V.8 st. 1 against st. 4; čl. IX.7 st. 2, 'Izuzetno od odredbe stava
(1)'); and the canton's law on the civil service, where it means 1991, says so ("Као уставни принцип, пропорционална
заступљеност базира се на попису становништва из 1991. године, док Анекс 7. не буде проглашен реализованим",
Zakon o državnoj službi u BPK Goražde, 3/18, 6/20, 5/24, čl. 3 st. 2). `no_collision_if_last_is_1991` shows what that
reading would do.

**Changed after the comparison** (MH-1127; the blind version is the commit before). It encoded 'do potpune provedbe
Aneksa 7.' as a `Bool` the witness set to false, which hid a determination. It is now the open term `annex7Pending`, as in
the first module and in BIH-0390, and the theorems take it as a hypothesis. Nothing else changed.
-/

namespace BihLaw.Findings.Bih0748CrossCheck

/-- Whose national composition is being determined. -/
inductive Staff where
  /-- all employees of the canton's Ministry of Internal Affairs, its Police Administration included -/
  | internalAffairsMinistry
  /-- all employees of the Police Administration alone (police officers, civil servants, 'namještenici') -/
  | policeAdministration
  /-- the police officers of the Police Administration alone -/
  | policeOfficers
  /-- all employees of another ministry of the canton -/
  | otherCantonalMinistry
  /-- staff of a body that is no cantonal ministry -/
  | other
  deriving DecidableEq

/-- What the demographic data are used for: Amendment CXXVIII takes one use out of čl. IX.7. -/
inductive Use where
  | staffComposition
  | electionOfDelegatesToHouseOfPeoples
  deriving DecidableEq

/-- One use of census data by a canton of the Federation. -/
structure Case where
  /-- the canton is Bosansko-podrinjski kanton Goražde -/
  bpk : Bool
  staff : Staff
  use : Use
  /-- the canton acts in its competences under čl. III.2 and III.4 of the Constitution -/
  cantonalCompetence : Bool
  /-- the year of the 'posljednji važeći popis stanovništva u Bosni i Hercegovini' -/
  lastValidCensus : Nat

/-! ## The canton's laws -/

def zupSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/15"
    article := "čl. 4" }

def zpsSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article := "čl. 4 st. 1" }

/-- ZUP čl. 4: "Sastav uposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu stanovništva na
teritoriji kantona, prema posljednjem važećem popisu stanovništva u BiH."

Conditions: the canton is BPK ('Kanton', čl. 1); the staff is the employees ('uposleni': "policijski službenici, državni
službenici i namještenici", čl. 63 st. 1) of the Ministry and the Police Administration, together or, for the latter,
alone; it is their composition that is determined. The article has no exception and no time limit. The law entered into
force on the eighth day after its publication on 25. 6. 2015 (čl. 86). Its čl. 2 st. 2 ("Rad Ministarstva i Uprave
policije zasniva se na … Ustavu Federacije Bosne i Hercegovine …") names the legal basis of their work; it does not say
that čl. 4 gives way, so no `yields` is set. -/
def interiorLaw : Norm Case Nat :=
  { source := zupSource
    enacted := 20150703
    scope := fun s => s.bpk = true ∧ s.use = .staffComposition ∧
      (s.staff = .internalAffairsMinistry ∨ s.staff = .policeAdministration)
    deontic := .duty fun s c => c = s.lastValidCensus }

/-- ZPS čl. 4 st. 1: "Struktura policijskih službenika u Upravi policije odražava nacionalni sastav stanovništva na
teritoriji koju obuhvata Kanton prema posljednjem važećem popisu stanovništva u Bosni i Hercegovini."

Conditions: BPK; the police officers employed in the Police Administration (čl. 2 st. 1: "Ovaj se Zakon primjenjuje na
policijske službenike zaposlene u Upravi policije u sastavu Ministarstva za unutrašnje poslove Kantona"); their national
composition. In force on the eighth day after publication on 5. 11. 2019 (čl. 148). -/
def policeOfficersLaw : Norm Case Nat :=
  { source := zpsSource
    enacted := 20191113
    scope := fun s => s.bpk = true ∧ s.use = .staffComposition ∧ s.staff = .policeOfficers
    deontic := .duty fun s c => c = s.lastValidCensus }

/-! ## The Constitution of the Federation -/

def constitutionSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- The 1991 rule still runs: Annex 7 of the General Framework Agreement is not fully implemented. -/
def annex7Pending : OpenTerm Case :=
  { term := "do potpune provedbe Aneksa 7."
    source := constitutionSource "čl. V.1 tač. c"
    decidedBy := "not named by the Constitution; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution gives no criterion or body for when Annex 7 is fully implemented" }

/-- The priority of the Federation's Constitution over cantonal law. Čl. IX.11d: "… ustavi kantona, zakoni, drugi propisi
i akti i sudska pravila bit će usklađeni sa Ustavom Federacije Bosne i Hercegovine."; čl. IV.C.10 st. 2 tač. b (the
Constitutional Court decides whether a law adopted by a canton's legislature is 'u skladu sa ovim ustavom'); čl. IV.C.12
tač. b (a law 'bilo kojeg kantona' found not to be so "neće se primjenjivati"). -/
def overCantonalLaw (src : Source) : Prop := ∃ n, src.jurisdiction = .canton n

/-- Čl. V.1 tač. c: "U izvršavanju svojih nadležnosti utvrđenih u članovima III. 2. i 4. svaki kanton će: … c) osigurati da
konstitutivni narodi i pripadnici grupe Ostalih budu proporcionalno zastupljeni u ministarstvima kantona. Takva
proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do potpune provedbe Aneksa 7."

Conditions: any canton, acting in its competences under čl. III.2 and III.4 (police forces: čl. III.4 tač. a,
"uspostavljanje i nadziranje policijskih snaga"); the staff of a cantonal ministry; Annex 7 not fully implemented (open term). The
Ministry is taken with its Police Administration, "kantonalna uprava u sastavu Ministarstva" (ZUP čl. 5 st. 1, čl. 14
st. 2). The paragraph speaks of representation in the ministry, so it is not stretched to a part of the staff taken
alone: a ministry could be proportional as a whole while one group of its employees is not. That the ministries' staff
and not the ministers are meant follows from čl. V.8 st. 1, which has its own rule for the government. The date of the
amendment that wrote tač. c is not given in the corpus text, so `enacted` is left unset; it orders nothing across legal
orders. -/
def cantonalMinistries : Norm Case Nat :=
  { source := constitutionSource "čl. V.1 tač. c"
    scope := fun s => s.cantonalCompetence = true ∧ s.use = .staffComposition ∧
      (s.staff = .internalAffairsMinistry ∨ s.staff = .otherCantonalMinistry) ∧ annex7Pending.Holds s
    outranks := overCantonalLaw
    deontic := .duty fun _ c => c = 1991 }

/-- Čl. IX.11a: "Konstitutivni narodi i grupa Ostalih će biti proporcionalno zastupljeni u javnim institucijama u
Federaciji BiH. Kao ustavni princip, takva proporcionalna zastupljenost će se bazirati na popisu iz 1991. godine, dok se
Aneks 7. u potpunosti ne provede, u skladu sa Zakonom o državnoj službi Bosne i Hercegovine. Ovaj opći princip će se
precizirati entitetskim zakonima. Entitetski zakoni će utvrditi konkretne rokove i reguliraće pomenuti princip, u skladu
sa regionalnom etničkom strukturom entiteta i kantona. Javne institucije u smislu ovog člana su ministarstva u Vladi
Federacije BiH i vladama kantona, općinski organi vlasti, kantonalni i općinski sudovi …"

Conditions: a public institution of the last sentence, here a ministry of a canton's government; Annex 7 not fully
implemented. The mandate to make the principle more precise is given to entity laws, not cantonal ones, and is for
deadlines and the 'regionalna etnička struktura', not for another census; the entity laws read keep 1991 for the civil
service (Zakon o državnoj službi u FBiH čl. 2 st. 2; Zakon o namještenicima u organima državne službe u FBiH čl. 4 st. 2). -/
def publicInstitutions : Norm Case Nat :=
  { source := constitutionSource "čl. IX.11a"
    scope := fun s => s.use = .staffComposition ∧
      (s.staff = .internalAffairsMinistry ∨ s.staff = .otherCantonalMinistry) ∧ annex7Pending.Holds s
    outranks := overCantonalLaw
    deontic := .duty fun _ c => c = 1991 }

/-- Amendment CXXVIII, čl. IX.7 st. 2: "Izuzetno od odredbe stava (1) ovog člana, objavljeni rezultati posljednjeg popisa
stanovništva u Bosni i Hercegovini koristit će se za izračunavanja koja zahtijevaju demografske podatke a potrebna su za
izbor delegata u Dom naroda." -/
def houseOfPeoplesException : Exception Case :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution
        act := "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 79/22, ispravka 80/22"
        article := "Amandman CXXVIII" }
    holds := fun s => s.use = .electionOfDelegatesToHouseOfPeoples }

/-- Čl. IX.7 (since Amendment CXXVIII st. 1): "Objavljeni rezultati popisa stanovništva iz 1991. godine na odgovarajući
način će se koristiti za sva izračunavanja koja zahtijevaju demografske podatke dok se Aneks 7. u potpunosti ne provede."

Condition: a calculation that needs demographic data (every `Case` is one), while Annex 7 is not fully implemented; st. 2
is its only exception. 'Na odgovarajući način' leaves room for how the 1991 results are used, not for the results of
another census instead. -/
def allCalculations : Norm Case Nat :=
  { source := constitutionSource "čl. IX.7"
    scope := fun s => annex7Pending.Holds s
    exceptions := [houseOfPeoplesException]
    outranks := overCantonalLaw
    deontic := .duty fun _ c => c = 1991 }

/-! ## The conflicts -/

/-- The canton's legal order is not the Federation's. -/
theorem orders_differ : Jurisdiction.canton "Bosansko-podrinjski" ≠ .fbih := by decide

/-- BPK determines the national composition of the staff of its Ministry of Internal Affairs, Police Administration
included. That Annex 7 is not fully implemented is a hypothesis of the theorems; the High Representative found so in
October 2022 ("Aneks VII Općeg okvirnog sporazuma za mir nije proglašen provedenim", preamble of the Decision in 79/22),
and nothing later on it was found in the corpus. The last census is given the year 2013; the corpus holds no text on that
census, and the proofs use only that the year is not 1991 (`conflict_of_later_census`). -/
def witness : Case :=
  { bpk := true, staff := .internalAffairsMinistry, use := .staffComposition, cantonalCompetence := true
    lastValidCensus := 2013 }

/-- The same for the police officers alone. -/
def officersWitness : Case := { witness with staff := .policeOfficers }

/-- In every case under both ZUP čl. 4 and čl. V.1 tač. c, a last valid census other than that of 1991 makes the conflict
genuine: legal orders and ranks differ, and neither text gives way to the other. -/
theorem conflict_of_later_census (s : Case) (ha : interiorLaw.scope s) (hb : cantonalMinistries.scope s)
    (h : s.lastValidCensus ≠ 1991) : GenuineConflictAt interiorLaw cantonalMinistries s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
      fun _ hc => h (Eq.trans (Eq.symm hc.1) hc.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- **ZUP čl. 4 against čl. V.1 tač. c of the Constitution.** The witness is the staff of BPK's Ministry of Internal
Affairs: 'uposleni u Ministarstvu i Upravi policije' for ZUP čl. 4, a 'ministarstvo kantona' for čl. V.1 tač. c, whose
1991 rule still runs. The law measures its composition by the last census, the Constitution by that of 1991; no
composition is measured by both. -/
theorem conflict (h7 : annex7Pending.Holds witness) : GenuineConflict interiorLaw cantonalMinistries :=
  ⟨witness, conflict_of_later_census witness ⟨rfl, rfl, .inl rfl⟩ ⟨rfl, rfl, .inl rfl, h7⟩ (by decide)⟩

/-- ZUP čl. 4 against čl. IX.11a, in the same case. -/
theorem conflict_public_institutions (h7 : annex7Pending.Holds witness) : GenuineConflict interiorLaw publicInstitutions :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, .inl rfl, h7⟩,
      fun _ hc => absurd (Eq.trans (Eq.symm hc.1) hc.2) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. IX.7 governs every staff calculation while Annex 7 is not fully implemented: its exception is for the election of
delegates only. -/
theorem allCalculations_applies {s : Case} (hu : s.use = .staffComposition) (h7 : annex7Pending.Holds s) :
    allCalculations.applies s := by
  refine ⟨h7, fun e he hs => ?_⟩
  cases he with
  | head =>
    have hs' : s.use = .electionOfDelegatesToHouseOfPeoples := hs
    rw [hu] at hs'
    cases hs'
  | tail _ h => cases h

/-- ZUP čl. 4 against čl. IX.7, in the same case. -/
theorem conflict_all_calculations (h7 : annex7Pending.Holds witness) : GenuineConflict interiorLaw allCalculations :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl rfl⟩, allCalculations_applies rfl h7,
      fun _ hc => absurd (Eq.trans (Eq.symm hc.1) hc.2) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- **ZPS čl. 4 st. 1 against čl. IX.7.** The structure of the police officers alone is a calculation that needs
demographic data, so čl. IX.7 requires the 1991 results for it whether or not čl. V.1 tač. c reaches a part of a
ministry's staff. -/
theorem conflict_police_officers (h7 : annex7Pending.Holds officersWitness) : GenuineConflict policeOfficersLaw allCalculations :=
  ⟨officersWitness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, allCalculations_applies rfl h7,
      fun _ hc => absurd (Eq.trans (Eq.symm hc.1) hc.2) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The rule to apply in the witness is the Constitution's (*lex superior*, `overCantonalLaw`): ZUP čl. 4 is
unconstitutional where it collides, which is the defect. -/
theorem constitution_prevails (h7 : annex7Pending.Holds witness) : Prevails cantonalMinistries interiorLaw witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl rfl, h7⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl rfl⟩,
    ⟨.superior, .inr (.inr ⟨_, rfl⟩), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact orders_differ hp.1
  | posterior => exact orders_differ hp.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact orders_differ h
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-! ## Controls: where nothing collides -/

/-- Once Annex 7 is fully implemented the 1991 rule ends and the last census can be used. -/
theorem no_collision_after_annex7 (s : Case) (h : ¬ annex7Pending.Holds s) :
    ¬ Collide interiorLaw cantonalMinistries s :=
  fun hc => h hc.2.1.1.2.2.2

/-- If the 'posljednji važeći popis' were that of 1991 (the reading not adopted, see the header), nothing would collide. -/
theorem no_collision_if_last_is_1991 (s : Case) (h : s.lastValidCensus = 1991) :
    ¬ Collide interiorLaw cantonalMinistries s :=
  fun hc => hc.2.2 1991 ⟨Eq.symm h, rfl⟩

/-! ## The same clash for the composition itself -/

/-- The shares of the groups, per thousand, in a population or in a staff. -/
structure Shares where
  bosniaks : Nat
  croats : Nat
  serbs : Nat
  others : Nat

/-- Two shares differ by at most `t` per thousand. -/
def Within (t a b : Nat) : Prop := a ≤ b + t ∧ b ≤ a + t

/-- A staff mirrors a population when each group's share is within `t`. The texts give no figure for the margin, so `t` is
a parameter. -/
def Mirrors (t : Nat) (population staff : Shares) : Prop :=
  Within t population.bosniaks staff.bosniaks ∧ Within t population.croats staff.croats ∧
    Within t population.serbs staff.serbs ∧ Within t population.others staff.others

/-- The norm about the composition: where it applies the staff mirrors the canton's population (`results`, by year of the
census) in a census that the norm lets be used. -/
def onComposition (results : Nat → Shares) (t : Nat) (n : Norm Case Nat) (census : Case → Nat) :
    Norm Case Shares :=
  { source := n.source, enacted := n.enacted, scope := n.scope, outranks := n.outranks
    deontic := .duty fun s staff => Mirrors t (results (census s)) staff }

/-- Whatever the margin `t`: if a group's share of the canton's population differs between the two censuses by more than
`2 * t` (stated for the Serbs; the other groups are the same), no staff mirrors both, and the conflict is genuine. The
corpus holds neither census's results, so the difference is a hypothesis; where it does not hold a staff can meet both by
coincidence, though the two rules still prescribe different censuses (`conflict`). -/
theorem composition_conflict (h7 : annex7Pending.Holds witness) (results : Nat → Shares) (t : Nat)
    (h : (results 2013).serbs + 2 * t < (results 1991).serbs ∨ (results 1991).serbs + 2 * t < (results 2013).serbs) :
    GenuineConflict (onComposition results t interiorLaw (·.lastValidCensus))
      (onComposition results t cantonalMinistries (fun _ => 1991)) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl rfl, h7⟩, ?_⟩,
    unsettled_of_order_ne orders_differ (fun h => h) (fun h => h)⟩
  intro staff hc
  have h₁ : Within t (results 2013).serbs staff.serbs := hc.1.2.2.1
  have h₂ : Within t (results 1991).serbs staff.serbs := hc.2.2.2.1
  unfold Within at h₁ h₂
  omega

end BihLaw.Findings.Bih0748CrossCheck
