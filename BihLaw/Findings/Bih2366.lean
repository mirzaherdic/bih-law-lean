import BihLaw.Defeasible

/-!
# BIH-2366: judge of a court of the Federation finally convicted of an offence punishable by imprisonment: the mandate ends by law on that day (Zakon o VSTV čl. 88 st. 1 tač. g, st. 4) vs lasts for life unless the judge resigns, retires or is dismissed by the Council (Ustav Federacije Bosne i Hercegovine čl. IV.C.6 tač. 3, V.11 tač. 3, VI.7 tač. 4)

Formalized in MH-1783.

* Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (Službeni glasnik BiH 25/04 to 50/24), čl. 88 st. 1 tač. g (added by 63/23): 'Mandat sudije ili tužioca prestaje: … kada je pravosnažnom presudom
  osuđen za krivično djelo za koje je zakonom predviđena kazna zatvora.' St. 4: 'Mandat sudije ili tužioca iz tač. (e) i (f) ističe na dan koji utvrdi Vijeće, a iz tačke g) stav (1) ovog člana na dan
  pravosnažnosti presude.' So no decision of the Council is needed, unlike a dismissal (tač. e).
* Ustav Federacije Bosne i Hercegovine, čl. V.11 tač. 3: 'Sudije kantonalnih sudova, osim sudija u rezervi, imenuju se doživotno, osim ako ne podnesu ostavku, ako se ne penzionišu ili ne budu s razlogom smijenjeni od strane Visokog
  sudskog i tužilačkog vijeća u skladu sa zakonom Federacije.' Čl. IV.C.6 tač. 3 (st. 5 since Amendment CXXIII, 79/22) says the same of the Supreme Court, 'ukoliko ovim ustavom nije drugačije utvrđeno' (no provision
  read does so for this case), and čl. VI.7 tač. 4 of the municipal courts, without 's razlogom'.

**The list of ways out is closed.** 'Imenuju se doživotno, osim ako …' states a rule and its exceptions; the next sentence adds the reorganisation of the courts as a further, exceptional way
('isto tako može izuzetno prestati sudijska funkcija'), which would be needless if the list were open. A conviction is not in it, and a dismissal needs the Council. The other reading, not taken: the list names the ways out in general and leaves the grounds to the law
(`apart_if_list_open`).

**Witness.** A judge, not of the reserve, who has not resigned or retired and whom the Council has not dismissed; the conviction became final yesterday. Once the Council dismisses the judge, both norms agree
(`apart_once_dismissed`): the collision is about the need for its decision and the time until it.

**Priority.**
* Zakon o VSTV čl. 93: 'Zakoni ili zakonske odredbe sadržane u zakonima koji su na snazi u Republici Srpskoj, Federaciji Bosne i Hercegovine i Brčko Distriktu … moraju se uskladiti s ovim zakonom,
  a one odredbe koje nisu u skladu s ovim zakonom prestaju da važe.' It names laws and provisions in laws, not constitutions, so it does not end the entity's provision.
* The Constitution of BiH, čl. III st. 3 tač. b, has the entities comply with it 'kao i odluka institucija Bosne i Hercegovine'. If a state law is such a decision, that names the norm to apply; it
  does not remove the collision.
* Two legal orders, no clause by which one norm gives way to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih2366

open BihLaw

inductive Court where
  | supreme
  | cantonal
  | municipal
  deriving DecidableEq, Repr

/-- A judge of a court of the Federation. -/
structure Judge where
  court : Court
  /-- a reserve judge, not appointed for life -/
  reserve : Bool
  resigned : Bool
  retired : Bool
  /-- dismissed for cause by the Council in accordance with the law -/
  dismissed : Bool
  /-- not selected after a reorganisation of the courts in the transitional period -/
  reorganised : Bool
  /-- convicted by a final judgment -/
  finallyConvicted : Bool
  /-- the law provides imprisonment for the offence -/
  prisonOffence : Bool
  deriving DecidableEq, Repr

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

def constitution (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08", article }

/-- Čl. 88 st. 1 tač. g with st. 4 (quoted above). Conditions: a final conviction; an offence for which the law provides imprisonment. Conduct: the judge is held to be in office (`true`). Compliant: not. -/
def mandateEnds : Norm Judge Bool :=
  { source := stateLaw "čl. 88 st. 1 tač. g, st. 4"
    scope := fun j => j.finallyConvicted = true ∧ j.prisonOffence = true
    deontic := .duty fun _ c => c = false }

/-- The constitutional rule (quoted above) for the judges of the court `k`. Conditions: not a reserve judge; none of the ways out the article names. Compliant: the judge is held to be in office. -/
def forLife (k : Court) : Norm Judge Bool :=
  { source := constitution (match k with | .supreme => "čl. IV.C.6 tač. 3" | .cantonal => "čl. V.11 tač. 3" | .municipal => "čl. VI.7 tač. 4")
    scope := fun j => j.court = k ∧ j.reserve = false ∧ j.resigned = false ∧ j.retired = false ∧ j.dismissed = false ∧ j.reorganised = false
    deontic := .duty fun _ c => c = true }

/-- The conviction is final; the Council has decided nothing. -/
def convicted (k : Court) : Judge :=
  { court := k, reserve := false, resigned := false, retired := false, dismissed := false, reorganised := false, finallyConvicted := true, prisonOffence := true }

/-- Witness: `convicted`, in each of the three kinds of court. The state law ends the mandate that day; the Constitution keeps the judge in office until the Council dismisses them. -/
theorem conflict_at (k : Court) : GenuineConflict mandateEnds (forLife k) :=
  ⟨convicted k, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
      fun c ⟨h1, h2⟩ => Bool.noConfusion ((show c = false from h1).symm.trans (show c = true from h2))⟩,
    unsettled_of_order_ne (by cases k <;> decide) (fun h => h) (fun h => h)⟩

theorem conflict : GenuineConflict mandateEnds (forLife .cantonal) := conflict_at .cantonal

theorem conflict_supreme : GenuineConflict mandateEnds (forLife .supreme) := conflict_at .supreme

theorem conflict_municipal : GenuineConflict mandateEnds (forLife .municipal) := conflict_at .municipal

/-- Control: once the Council has dismissed the judge, nothing collides. -/
theorem apart_once_dismissed (k : Court) (j : Judge) (h : j.dismissed = true) : ¬ Collide mandateEnds (forLife k) j :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.2.2.1)

/-- The constitutional rule on the reading not taken: a ground laid down in the law on the Council is a way out too. -/
def forLifeOpenList (k : Court) : Norm Judge Bool :=
  { forLife k with exceptions := [⟨stateLaw "čl. 88 st. 1 tač. g", mandateEnds.scope⟩] }

theorem apart_if_list_open (k : Court) (j : Judge) : ¬ Collide mandateEnds (forLifeOpenList k) j :=
  fun ⟨h1, h2, _⟩ => h2.2 _ (List.mem_singleton.mpr rfl) h1.1

end BihLaw.Findings.Bih2366
