import BihLaw.Defeasible

/-!
# BIH-2069 (rejected): building parcels from a division made against the planning rules (FBiH Zakon o građevinskom zemljištu čl. 81, čl. 19 with čl. 78)

* Čl. 81: 'Ako se na ostalom građevinskom zemljištu na kojem postoji pravo vlasništva provodi dioba katastarskih parcela na osnovu nasljeđivanja ili
  prenosa prava vlasništva pravnim poslom, takva dioba može biti pravni osnov za obrazovanje građevinskih parcela na tom zemljištu, ukoliko dioba nije
  provedena saglasno propisima o planiranju i uređenju prostora.'
* Čl. 19: 'Oblik i površina parcele gradskog građevinskog zemljišta može se mijenjati samo u skladu sa postupkom privođenja zemljišta namjeni, na osnovu
  prostornog plana ili plana parcelacije.' Čl. 78 applies the rules on town building land to other building land.
* Zakon o prostornom planiranju i korištenju zemljišta (2/06) čl. 50 st. 1: 'Parcelacija se vrši na ažurnim geodetsko-katastarskim planovima …, a prema
  planskom dokumentu koji je osnova za odobravanje građenja na odnosnom zemljištu.'

Formalized in MH-1492.

**Čl. 81 is read as printed.** It has very likely lost a 'ne' ('ne može biti pravni osnov'); with it the two articles agree (`agree_if_corrected`). The defect is one of
the text, not a clash of two rules.

**As printed, against čl. 19**: čl. 81 reaches only other building land, in private ownership, divided on inheritance or transfer, against the planning rules; čl. 19 with čl.
78 every change of a building-land parcel. Čl. 81 is strictly narrower in the same act and prevails (`settled`, `not_genuine`).

**As printed, against the planning law**: that law regulates 'korištenje zemljišta na nivou Federacije' (its čl. 1), the land of the works the Federal
Ministry permits (its čl. 40). So the conditions cross, and the planning law, later (in force on the eighth day after 18 January 2006, čl. 118) and
of the same order and rank, prevails where both apply (`planning_settled`). Were its čl. 50 a rule for all land, čl. 81 would be the earlier special rule against
a later general one (`conflict_if_general`); its čl. 1 excludes that.
-/

namespace BihLaw.Findings.Bih2069

inductive Land where
  /-- 'gradsko građevinsko zemljište' -/
  | town
  /-- 'ostalo građevinsko zemljište' -/
  | other
  deriving DecidableEq, Repr

/-- The forming of parcels on building land. -/
structure Case where
  land : Land
  /-- 'na kojem postoji pravo vlasništva' -/
  privatelyOwned : Bool
  /-- a division on inheritance or on a transfer of ownership -/
  division : Bool
  /-- the division was carried out 'saglasno propisima o planiranju i uređenju prostora' -/
  followsPlanningRules : Bool
  /-- land of works the Federal Ministry permits (planning law čl. 1, 40) -/
  federalLevel : Bool
  deriving Repr

/-- What the new building parcel rests on. -/
inductive ParcelBasis where
  | plan
  | divisionAlone
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

def planningSrc : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article := "čl. 50 st. 1" }

/-- Čl. 81 as printed (quoted above). `enacted`: the day of publication, 30 November 2005; the day čl. 97 names is earlier still. -/
def divisionSuffices : Norm Case ParcelBasis :=
  { source := src "čl. 81"
    enacted := 20051130
    scope := fun s => s.land = .other ∧ s.privatelyOwned = true ∧ s.division = true ∧ s.followsPlanningRules = false
    deontic := .permission fun _ b => b = .divisionAlone }

/-- Čl. 19, extended by čl. 78 (quoted above). -/
def onlyByPlan : Norm Case ParcelBasis :=
  { source := src "čl. 19 (čl. 78)"
    enacted := 20051130
    scope := fun s => s.land = .town ∨ s.land = .other
    deontic := .duty fun _ b => b = .plan }

/-- Planning law čl. 50 st. 1 (quoted above). Its st. 2 (no detailed plan yet) also asks for a plan, that of the wider area. -/
def planningLaw : Norm Case ParcelBasis :=
  { source := planningSrc
    enacted := 20060126
    scope := fun s => s.federalLevel = true
    deontic := .duty fun _ b => b = .plan }

/-- Two heirs divide a parcel outside town in a way the plan does not allow. -/
theorem collide : Collide divisionSuffices onlyByPlan ⟨.other, true, true, false, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr rfl),
    .divisionAlone, rfl, fun h => ParcelBasis.noConfusion h⟩

theorem settled : Settled divisionSuffices onlyByPlan :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h.1, ⟨.town, true, true, false, false⟩, Or.inl rfl, fun h => Land.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-2069 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict divisionSuffices onlyByPlan :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The later planning law prevails where it applies. -/
theorem planning_settled : Settled planningLaw divisionSuffices := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact Bool.noConfusion (hp.2.2.1 ⟨.other, true, true, false, false⟩ ⟨rfl, rfl, rfl, rfl⟩ : false = true)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

theorem planning_not_genuine : ¬ GenuineConflict divisionSuffices planningLaw :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr planning_settled) h

/-- What that rests on: a planning rule for all land would leave the pair open. -/
def planningGeneral : Norm Case ParcelBasis :=
  { planningLaw with scope := fun _ => True }

theorem conflict_if_general : GenuineConflict divisionSuffices planningGeneral :=
  ⟨⟨.other, true, true, false, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      .divisionAlone, rfl, fun h => ParcelBasis.noConfusion h⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, ⟨.town, true, true, false, false⟩, trivial, fun h => Land.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Čl. 81 with the lost 'ne': such a division may not be the basis. -/
def corrected : Norm Case ParcelBasis :=
  { divisionSuffices with deontic := .duty fun _ b => b ≠ .divisionAlone }

theorem agree_if_corrected (s : Case) : ¬ Collide corrected onlyByPlan s :=
  fun h => h.2.2 .plan ⟨fun e => ParcelBasis.noConfusion e, rfl⟩

end BihLaw.Findings.Bih2069
