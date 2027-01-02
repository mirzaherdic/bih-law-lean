import BihLaw.Defeasible

/-!
# BIH-4554, cross-check (MH-3976)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Pravilnik o nostrifikaciji i ekvivalenciji inostranih
svjedodžbi/obrazovnih isprava u osnovnoj i srednjoj školi (Službene novine Kantona Sarajevo 10/25, 29/26), read whole;
Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (Službene novine Kantona Sarajevo 27/24),
čl. 1, 8–10, 33, 67, 71, 73, 141 and every paragraph on education abroad.

## Readings

* *'Polaganje razlike predmeta'* (law čl. 9 st. 4) is the sitting of exams in the subjects, or their content, that the
  foreign curriculum lacks. The law uses the words so itself: 'obavezu učenika da polaže dopunske ispite kao razliku
  predmeta' (čl. 71 st. 7), 'položi razliku predmeta u odnosu na nastavni plan i program' (čl. 67 st. 4). The
  rulebook's čl. 9, headed 'Polaganje dopunskih ispita', orders 'razredni odnosno predmetni' exams for that very reason.
  Were they different exams, nothing would collide (`no_collision_if_other_exams`).
* *'Nemaju obavezu'* (law čl. 9 st. 4) frees the pupil from the duty, so the Ministry may not lay it on the pupil by
  its rješenje. The pupil may still sit an exam by choice (rulebook čl. 6 st. 6 gives such a right).
* *The pupil's certificate goes through the same procedure*: law čl. 9 st. 1 asks for ekvivalencija of whoever acquired
  part of the education abroad, and st. 4 lifts only the special programme of st. 2 and the exams, not the
  ekvivalencija. The rulebook makes no exception for exchanges.
* *'Znatno razlikuju'* is what the Ministry finds in the procedure ('ako se … utvrdi'); the finding made is the
  condition, so the model takes it as a fact of the case.
-/

namespace BihLaw.Findings.Bih4554CrossCheck

def pravilnik (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Pravilnik o nostrifikaciji i ekvivalenciji inostranih svjedodžbi/obrazovnih isprava u osnovnoj i srednjoj školi",
    gazette := "Službene novine Kantona Sarajevo 10/25, 29/26", article }

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- A person whose foreign school certificate the Ministry is asked to recognise. -/
structure Predmet where
  /-- Nostrifikacija or ekvivalencija of a certificate acquired outside BiH is decided (rulebook čl. 1, 8 st. 2). -/
  postupakPriznavanja : Bool
  /-- The certificate was issued on the territory of the former SFRJ by 6 April 1992 (rulebook čl. 10). -/
  bivsaSFRJdo1992 : Bool
  /-- The procedure found that the foreign curriculum differs considerably from that of the Canton (čl. 9 st. 1). -/
  utvrdjenaZnatnaRazlika : Bool
  /-- A pupil of a school in the Canton (law čl. 9 st. 4). -/
  ucenikSkoleUKantonu : Bool
  /-- Part of the education was acquired abroad under an international pupil exchange programme. -/
  medjunarodnaRazmjena : Bool
  /-- The pupil has a certificate, diploma or other document on the successful completion of that programme. -/
  dokazOZavrsetkuRazmjene : Bool

/-- What the Ministry's rješenje says about exams. -/
structure Rjesenje where
  /-- It lays down a duty to sit class or subject exams in the differences. -/
  obavezaIspita : Bool

/-- Rulebook čl. 10: such a certificate goes through no procedure. -/
def svjedodzbaSFRJ : Exception Predmet :=
  { source := pravilnik "čl. 10", holds := fun s => s.bivsaSFRJdo1992 = true }

/-- Rulebook čl. 9 st. 1: "Rješenjem iz člana 8. stav (2) ovog pravilnika utvrđuje se obaveza polaganja razrednih odnosno
predmetnih ispita ako se u postupku nostrifikacije odnosno ekvivalencije inostrane svjedodžbe utvrdi da se nastavni plan
i program po kojim je inostrana svjedodžba stečena znatno razlikuju od nastavnog plana i programa u Kantonu Sarajevo." -/
def ispiti : Norm Predmet Rjesenje :=
  { source := pravilnik "čl. 9 st. 1",
    enacted := 20250314,
    scope := fun s => s.postupakPriznavanja = true ∧ s.utvrdjenaZnatnaRazlika = true,
    exceptions := [svjedodzbaSFRJ],
    deontic := .duty fun _ r => r.obavezaIspita = true }

/-- Law čl. 9 st. 4: "Učenici škole u Kantonu koji su dio obrazovanja stekli u inostranstvu po programu međunarodne
razmjene učenika i imaju certifikat/uvjerenje, diplomu i/ili drugi dokument o priznanju o uspješno završenom završetku
međunarodnog programa razmjene, nemaju obavezu pohađanja posebnog programa iz stava (2) ovog člana, niti imaju obavezu
polaganja razlike predmeta." In force since 19 July 2024 (čl. 141). -/
def bezRazlike : Norm Predmet Rjesenje :=
  { source := zakon "čl. 9 st. 4",
    enacted := 20240719,
    scope := fun s => s.ucenikSkoleUKantonu = true ∧ s.medjunarodnaRazmjena = true ∧
      s.dokazOZavrsetkuRazmjene = true,
    deontic := .duty fun _ r => r.obavezaIspita = false }

/-- A pupil of a secondary school in Sarajevo spent a school year abroad on an international exchange, has its
certificate of completion, and asks for ekvivalencija of the class; the foreign curriculum is found to differ
considerably. -/
def witness : Predmet :=
  { postupakPriznavanja := true, bivsaSFRJdo1992 := false, utvrdjenaZnatnaRazlika := true,
    ucenikSkoleUKantonu := true, medjunarodnaRazmjena := true, dokazOZavrsetkuRazmjene := true }

/-- In `witness` the rulebook has the rješenje lay down the duty to sit exams, and the law says that this pupil has no
such duty. A bylaw against the law it was issued under (law čl. 9 st. 3), neither yielding. -/
theorem conflict : GenuineConflict ispiti bezRazlike := by
  refine ⟨witness, ⟨⟨by simp [ispiti, witness], by simp [ispiti, svjedodzbaSFRJ, witness]⟩,
    ⟨by simp [bezRazlike, witness], by simp [bezRazlike]⟩, ?_⟩, ?_⟩
  · intro r ⟨h1, h2⟩
    have h1' : r.obavezaIspita = true := h1
    have h2' : r.obavezaIspita = false := h2
    rw [h1'] at h2'
    cases h2'
  · exact unsettled_of_rank_ne (by simp [ispiti, bezRazlike, pravilnik, zakon]) (fun h => h) (fun h => h)

/-- The law is the norm to apply: the rulebook's later date changes nothing. -/
theorem law_prevails : Prevails bezRazlike ispiti witness :=
  (superior_beats_posterior (a := bezRazlike) (b := ispiti) (s := witness) rfl (by decide)
    (fun h => h) (fun h => h)
    ⟨by simp [bezRazlike, witness], by simp [bezRazlike]⟩
    ⟨by simp [ispiti, witness], by simp [ispiti, svjedodzbaSFRJ, witness]⟩).2

/-- The reading not taken: the exams of the rulebook and the 'razlika predmeta' of the law are two things, each
decided separately. -/
structure DvaPitanja where
  razredniPredmetniIspit : Bool
  razlikaPredmeta : Bool

/-- Control: on that reading a rješenje with the one and without the other keeps both, in every case. -/
theorem no_collision_if_other_exams (s : Predmet) :
    ¬ Collide (S := Predmet) (C := DvaPitanja)
      { source := ispiti.source, scope := ispiti.scope, exceptions := ispiti.exceptions,
        deontic := .duty fun _ r => r.razredniPredmetniIspit = true }
      { source := bezRazlike.source, scope := bezRazlike.scope,
        deontic := .duty fun _ r => r.razlikaPredmeta = false } s :=
  fun h => h.2.2 { razredniPredmetniIspit := true, razlikaPredmeta := false } ⟨rfl, rfl⟩

/-- Control: a pupil who was abroad outside an exchange programme is not freed, and nothing collides. -/
theorem no_collision_without_exchange (s : Predmet) (h : s.medjunarodnaRazmjena = false) :
    ¬ Collide ispiti bezRazlike s := by
  intro ⟨_, ⟨⟨_, he, _⟩, _⟩, _⟩
  rw [h] at he
  cases he

end BihLaw.Findings.Bih4554CrossCheck
