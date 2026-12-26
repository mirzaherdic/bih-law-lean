import BihLaw.Defeasible

/-!
# BIH-2285: first-instance court for a juvenile tried together with an adult: municipal (FBiH courts law čl. 27 tač. 1) vs second-instance court (FBiH law on juveniles čl. 15 st. 2 with čl. 79 st. 2)

Formalized in MH-1711. "ZS": Zakon o sudovima u Federaciji Bosne i Hercegovine (38/05, in force 12. 7. 2005; 22/06 left the fourth indent of čl. 27
tač. 1 a) as it was). "ZM": Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (7/14, in force 6. 2. 2014, applied a year
later, čl. 202).

* ZS čl. 27: 'Općinski sud je nadležan: 1) U krivičnim predmetima: a) da u prvom stepenu sudi: … - u svim krivičnim postupcima protiv maloljetnika;'
* ZS čl. 80 st. 2: 'U slučaju da je ovaj Zakon u suprotnosti sa drugim zakonima u Federaciji primjenjivat će se ovaj Zakon.' St. 3 (52/14) excepts
  'posebnih nadležnosti Vrhovnog suda' only.
* ZM čl. 15 st. 1 and 2: 'Za sva krivična djela koja je učinio maloljetnik nadležan je da odlučuje sud prvog stepena.' 'Sud drugog stepena je nadležan
  odlučivati o žalbama protiv odluka prvostepenih sudova, a u slučajevima iz člana 79. stav (2) ovog zakona sudi u prvom stepenu.'
* ZM čl. 79 st. 2: 'Izuzetno, nakon okončanog pripremnog postupka, a na obrazložen prijedlog tužitelja, postupak prema maloljetniku može se spojiti sa
  postupkom protiv punoljetne osobe … samo ako je spajanje postupka neophodno za svestrano razrješenje stvari. O spajanju postupka odlučuje sudija za
  maloljetnike.'

**The courts.** The court above the municipal one is the cantonal court (ZS čl. 28 tač. 2 a). The conduct is which court tries the juvenile's part at
first instance.

**No reservation in the ZS.** The first indent of the same item has one ('ako posebnim zakonom nije određena nadležnost drugog suda'), and so has čl. 28
tač. 1 a); the fourth indent has none, so `yields` is unset. Čl. 28 tač. 3 g) ('druge poslove određene zakonom') stands under 'Ostalo', apart from the
competence at first and second instance, and is not read as such a reservation (as in BIH-1866). The other reading: `settled_if_reservation`.

**Priority.** The ZM is later and its rule strictly narrower. The clause of ZS čl. 80 st. 2 points to the ZS. The rules point opposite ways,
which `docs/method/conflicts.md` keeps as a finding (BIH-1600). That holds only if the ZM has no clause of its own on contrary laws ("Two laws that
each claim priority"). Čl. 11, added here in the cross-check (MH-2103), may be one: the criminal laws it names 'i drugi opći propisi, primjenjuju se ako
ovim zakonom nije drugačije propisano'. Whether 'drugi opći propisi' reaches the ZS is open, and the finding stays a candidate. No such clause: čl. 13 ('postupak vode sudovi određeni ovim zakonom') names courts and says nothing of other laws; čl. 201 ('uskladit će se
odredbe … drugih propisa iz oblasti zaštite prava djece i maloljetnika sa ovim zakonom') orders laws to be aligned and does not name the ZS. If any of
these were such a clause, being later it would settle the pair (`settled_if_juvenile_law_has_clause`).
-/

namespace BihLaw.Findings.Bih2285

/-- Criminal proceedings against one defendant, ready for trial at first instance. Ages in completed years. -/
structure Trial where
  ageAtOffence : Nat
  ageNow : Nat
  /-- The offence was committed together with an adult (ZM čl. 79 st. 1). -/
  withAdult : Bool
  /-- The preparatory proceedings are finished (ZM čl. 79 st. 2). -/
  preparatoryFinished : Bool
  /-- The prosecutor made a reasoned motion for joinder (ZM čl. 79 st. 2). -/
  motion : Bool
  /-- The judge for juveniles joined the case with the adult's (ZM čl. 79 st. 2). -/
  joined : Bool
  /-- The offence carries more than ten years or long-term imprisonment (ZS čl. 28 tač. 1 a). -/
  overTenYears : Bool
  deriving Repr

/-- The court that tries this defendant at first instance. -/
inductive Court where
  | municipal
  | cantonal
  deriving DecidableEq, Repr

/-- A juvenile: 14 to 17 at the time of the offence (ZM čl. 2 st. 2 and 3, čl. 3 st. 1 and 2; the ZS has no definition). -/
def Trial.juvenile (s : Trial) : Prop := 14 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18

def courtsAct : String := "Zakon o sudovima u Federaciji Bosne i Hercegovine"

def juvenileLawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article := "čl. 15 st. 2, čl. 79 st. 2" }

/-- The ground for joinder, judged by the judge for juveniles without appeal (ZM čl. 79 st. 2 and 5). -/
def necessary : OpenTerm Trial :=
  { term := "ako je spajanje postupka neophodno za svestrano razrješenje stvari"
    source := juvenileLawSource
    decidedBy := "the judge for juveniles, on the prosecutor's motion; no appeal (čl. 79 st. 5)"
    why := "the law gives no criteria" }

/-- ZS čl. 27 tač. 1 a), fourth indent (quoted above). Condition: criminal proceedings against a juvenile ('svim'). Compliant: the municipal court.
ZS čl. 80 st. 2 puts it before other laws of the Federation. -/
def municipalCourt : Norm Trial Court :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := courtsAct,
        gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 27 tač. 1" }
    enacted := 20050712
    scope := fun s => s.juvenile
    overrides := fun src => src.act ≠ courtsAct
    deontic := .duty fun _ c => c = .municipal }

/-- ZM čl. 15 st. 2 with čl. 79 st. 2 (quoted above). Conditions: a juvenile, under 23 at the trial (čl. 14), an offence together with an adult,
preparatory proceedings finished, the prosecutor's motion, joinder necessary and ordered. Compliant: the second-instance court. -/
def secondInstanceCourt : Norm Trial Court :=
  { source := juvenileLawSource
    enacted := 20140206
    scope := fun s => s.juvenile ∧ s.ageNow < 23 ∧ s.withAdult = true ∧ s.preparatoryFinished = true ∧ s.motion = true ∧
      necessary.Holds s ∧ s.joined = true
    deontic := .duty fun _ c => c = .cantonal }

/-- A 17-year-old charged with an adult with one aggravated murder (Krivični zakon FBiH čl. 166 st. 2); the cases were joined. -/
def witness : Trial :=
  { ageAtOffence := 17, ageNow := 17, withAdult := true, preparatoryFinished := true, motion := true, joined := true, overTenYears := true }

/-- The same with an offence of up to ten years. -/
def lighter : Trial := { witness with overTenYears := false }

/-- The narrower norm is that of the ZM: a juvenile tried alone falls under the ZS rule only. -/
theorem special : PrevailsBy .specialis secondInstanceCourt municipalCourt :=
  ⟨rfl, rfl, fun _ h => h.1, { witness with withAdult := false }, by show Trial.juvenile _; unfold Trial.juvenile; decide,
    fun h => Bool.false_ne_true h.2.2.1⟩

/-- The ZM is the later law. -/
theorem later : PrevailsBy .posterior secondInstanceCourt municipalCourt :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- ZS čl. 80 st. 2 points to the ZS. -/
theorem clause_for_courts_law : PrevailsBy .express municipalCourt secondInstanceCourt :=
  Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩

theorem unsettled : ¬ Settled municipalCourt secondInstanceCourt ∧ ¬ Settled secondInstanceCourt municipalCourt :=
  ⟨fun h => h.2 .posterior later, fun h => h.2 .express clause_for_courts_law⟩

/-- Wherever the ZM rule governs, the two name different courts. -/
theorem collide_of_scope {s : Trial} (h : secondInstanceCourt.scope s) : Collide municipalCourt secondInstanceCourt s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h.1, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨h1, h2⟩
  rw [h1] at h2
  exact Court.noConfusion h2

theorem governed {s : Trial} (hj : s.ageAtOffence = 17) (hn : s.ageNow = 17) (ha : s.withAdult = true)
    (hp : s.preparatoryFinished = true) (hm : s.motion = true) (hs : s.joined = true) (h : Determined [necessary] s) :
    secondInstanceCourt.scope s :=
  ⟨by unfold Trial.juvenile; omega, by omega, ha, hp, hm, h necessary (List.Mem.head _), hs⟩

/-- The witness in words: a 17-year-old and an adult are charged with one aggravated murder; after the preparatory proceedings the judge for juveniles
finds joinder necessary and joins the cases on the prosecutor's motion. ZS čl. 27 gives the trial of the juvenile to the municipal court, ZM čl. 15
st. 2 to the cantonal court as the court of second instance. -/
theorem conflict (h : Determined [necessary] witness) : GenuineConflict municipalCourt secondInstanceCourt :=
  ⟨witness, collide_of_scope (governed rfl rfl rfl rfl rfl rfl h), unsettled⟩

/-- The same for an offence of up to ten years: neither text makes the penalty a condition. -/
theorem conflict_lighter (h : Determined [necessary] lighter) : GenuineConflict municipalCourt secondInstanceCourt :=
  ⟨lighter, collide_of_scope (governed rfl rfl rfl rfl rfl rfl h), unsettled⟩

/-! ## Other readings -/

/-- ZM čl. 15 st. 2 read as reaching only offences the cantonal court tries for the adult ('sudijom nadležnog suda', čl. 79 st. 3). -/
def onlyOverTen : Norm Trial Court :=
  { secondInstanceCourt with scope := fun s => secondInstanceCourt.scope s ∧ s.overTenYears = true }

/-- That narrower reading does not remove the conflict. -/
theorem conflict_if_only_over_ten (h : Determined [necessary] witness) : GenuineConflict municipalCourt onlyOverTen := by
  have hs := governed (s := witness) rfl rfl rfl rfl rfl rfl h
  have hc := collide_of_scope hs
  exact ⟨witness, ⟨hc.1, Norm.applies_of_no_exceptions rfl ⟨hs, rfl⟩, hc.2.2⟩,
    fun h => h.2 .posterior later, fun h => h.2 .express clause_for_courts_law⟩

/-- 'Postupci protiv maloljetnika' read as proceedings against juveniles alone. -/
def onlyAlone : Norm Trial Court :=
  { municipalCourt with scope := fun s => s.juvenile ∧ s.joined = false }

/-- On that reading the joined trial falls under the ZM only and nothing collides. -/
theorem no_collision_if_joined_trial_apart (s : Trial) : ¬ Collide onlyAlone secondInstanceCourt s := by
  intro ⟨h1, h2, _⟩
  have e : s.joined = true := h2.1.2.2.2.2.2.2
  exact Bool.false_ne_true (h1.1.2.symm.trans e)

/-- No rule but the clause of ZS čl. 80 st. 2 points to the ZS. -/
theorem settled_unless_clause (ov ov' yi : Source → Prop) (hov : ¬ ov secondInstanceCourt.source) :
    Settled { secondInstanceCourt with overrides := ov' } { municipalCourt with overrides := ov, yields := yi } := by
  refine ⟨⟨.posterior, rfl, later⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    obtain ⟨t, hb, ha⟩ := special.2.2.2
    exact ha (hp.2.2.1 t hb)
  | posterior => exact absurd hp.2.2.2.2 (show ¬ (20140206 : Nat) < 20050712 by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact hov h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (show ¬ Rank.law.Above .law by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- If ZS čl. 80 st. 2, a clause of an earlier law, does not bind the later legislator, the ZM prevails. -/
theorem settled_if_clause_not_prospective :
    Settled secondInstanceCourt { municipalCourt with overrides := fun _ => False } :=
  settled_unless_clause _ _ _ (fun h => h)

/-- If the fourth indent gave way to special laws, as the first does, nothing would be contrary to the ZS and its clause would not come in. -/
theorem settled_if_reservation :
    Settled secondInstanceCourt
      { municipalCourt with overrides := fun _ => False, yields := fun src => src.act ≠ courtsAct } :=
  settled_unless_clause _ _ _ (fun h => h)

/-- If the ZM has a clause of its own (čl. 11, 13 or 201 so read), the later clause would count and the earlier not, against this law. -/
theorem settled_if_juvenile_law_has_clause :
    Settled { secondInstanceCourt with overrides := fun src => src.act = courtsAct }
      { municipalCourt with overrides := fun src => src.act ≠ courtsAct ∧ src.act ≠ juvenileLawSource.act } :=
  settled_unless_clause _ _ _ (fun h => h.2 rfl)

end BihLaw.Findings.Bih2285
