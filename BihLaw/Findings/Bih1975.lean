import BihLaw.Defeasible

/-!
# BIH-1975: appointment and dismissal of the secretary of a municipal council in Zeničko-dobojski kanton: by the council (ZDK Zakon o lokalnoj samoupravi čl. 17 st. 4, 22 item 4) vs by the mayor (Ustav Federacije BiH čl. VI.6 tač. a)

Formalized in MH-1412. Rejected: the secretary of the council is not one of the 'općinski službenici' of čl. VI.6 (`not_genuine`).

**Is the secretary an 'općinski službenik'?** The Constitution does not define the word. Read as the officials of the municipal administration
the mayor leads, because:
* čl. VI.6 lists the powers of the executive: its officials carry out the policy and the regulations (tač. b) and cooperate with the ombudsmen
  (tač. c). The council is a separate organ (čl. VI.3 st. 1), which adopts its own rules of procedure (čl. VI.5 st. 1);
* the cantonal law draws the same line. The mayor appoints 'sve općinske službenike i namještenike' and leads 'rad općinskih službi i općinskih
  službenika' (čl. 23 st. 2 items 2, 4), while the council 'bira' its secretary to a 'dužnost' (čl. 17 st. 4), in the words used for its chair (st. 3);
* the civil service law, which the canton applies in the municipal services, calls an official a person 'postavljeno rješenjem na radno mjesto'
  (29/03 čl. 1 st. 2); the secretary is elected;
* the state Izborni zakon (čl. 2.12 st. 4) names 'sekretar općinskog vijeća' beside, not among, 'osobe profesionalno zaposlene u općinskim organima uprave'.

Against it: the word is general, and the civil service law of Bosansko-podrinjski kanton (čl. 75a st. 2) has the mayor start the recruitment of the
councils' secretaries. That law binds another canton and does not interpret the Constitution. On this wider reading the conflict stands
(`conflict_if_official`).

**Is the competence exclusive?** Yes: a post is filled by one act of one organ, and čl. VI.6 gives that act to the mayor. So both norms are duties
on the organ that appoints; the rejection does not rest on this point.
-/

namespace BihLaw.Findings.Bih1975

open BihLaw

/-- A post in a municipality of the canton that is to be filled or whose holder is to be dismissed. -/
inductive Post where
  | councilSecretary
  | administration
  deriving Repr, DecidableEq

/-- The organ that appoints and dismisses. -/
inductive Organ where
  | council
  | mayor
  deriving Repr, DecidableEq

/-- Ustav čl. VI.6 tač. a: "Općinski načelnik nadležan je za: a) imenovanje i smjenjivanje općinskih službenika". `official` says which posts are
those of 'općinski službenici'. `enacted` is not given; nothing here depends on it. -/
def constitution (official : Post → Prop) : Norm Post Organ :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. VI.6 tač. a" }
    enacted := 0
    scope := official
    deontic := .duty fun _ o => o = .mayor }

/-- Cantonal čl. 17 st. 4: "Općinsko vijeće bira, na prijedlog izabranih općinskih vijećnika, sekretara općinskog vijeća, koji tu dužnost obavlja
profesionalno." Čl. 22 item 4: the council "bira i smjenjuje … sekretara". `enacted` is not given; nothing here depends on it. -/
def cantonLaw : Norm Post Organ :=
  { source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o lokalnoj samoupravi",
                gazette := "Službene novine Zeničko-dobojskog kantona 13/98, 8/00, 2/05", article := "čl. 17 st. 4, 22 tač. 4" }
    enacted := 0
    scope := fun p => p = .councilSecretary
    deontic := .duty fun _ o => o = .council }

/-- The reading taken: the 'općinski službenici' are the officials of the administration the mayor leads. -/
def officialOfAdministration (p : Post) : Prop := p = .administration

/-- The wider reading, not taken: everyone who works for the municipality, the council's secretary included. -/
def anyOfficial (_ : Post) : Prop := True

/-- On the reading taken no post falls under both norms. -/
theorem no_common_post (p : Post) :
    ¬ ((constitution officialOfAdministration).applies p ∧ cantonLaw.applies p) :=
  fun h => Post.noConfusion (h.1.1.symm.trans h.2.1)

/-- So the two norms do not conflict. -/
theorem not_genuine : ¬ GenuineConflict (constitution officialOfAdministration) cantonLaw :=
  fun ⟨p, hc, _⟩ => no_common_post p ⟨hc.1, hc.2.1⟩

/-- On the wider reading they would: the secretary's post is to be filled by the mayor and by the council. -/
theorem conflict_if_official : GenuineConflict (constitution anyOfficial) cantonLaw :=
  ⟨.councilSecretary,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ho => Organ.noConfusion (ho.1.symm.trans ho.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1975
