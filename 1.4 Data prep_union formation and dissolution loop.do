
/*******************************************************************************************************************
The Changing Links Between Socioeconomic Status and Single Women's Entry Into Parenthood (Musni and Schnor, 2025)
********************************************************************************************************************/

/**********************************************************
DATA PREP FILE 4
April 2026
Tracking union formation and dissolution, 
creating partnership files through one giant loop

Follows work by Damiens et al., 2024
https://doi.org/10.14428/rqj2023.11.01.02
**********************************************************/


/* BOOKMARKS

	1 - Unmarried partner code 
	2 - Couple code
	3 - Partnership situation variable 
	4 - Union formation variable 
	5 - Date of partnership formation 
	6 - Type of partnership formation 
	7 - Union dissolution
	8 - Type and date of union dissolution
	9 - Wide dataset 
	10 - Monthly dataset in wide format

*/


forvalues val = 1996/2015 {
	
	//Directories setup 

	global famties 	`""/mnt/DEMO_FAMILYTIES/""'  					
	global schn 	`""/mnt/DEMO_SCHN/""'  
	global outpath 	`""/home/dmusni/PAPER 1 - FamTies, SES singmom/Partnership Files/""' 
	global flow 	`""/home/dmusni/PAPER 1 - FamTies, SES singmom/Flow Files with TMig/""' 
	
	local valone = `val'+1

//Getting the files

	cd $outpath 
	use DM_hhvar`val'_FAMILYTIES.dta, clear						//ADJUST TO YEAR
	append using DM_hhvar`valone'_FAMILYTIES.dta   	 			//ADJUST TO YEAR+1
	
	//applying this code only to women in my sample 
	merge m:1 ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/DM_women14to49_larger.dta", keepusing(womsample)
	//I keep only the households with the women in my sample
	egen has_women = max(womsample), by(ID_HH_C)
	keep if has_women==1
	drop _merge 

	
*****************************************************	
**# Bookmark #1 Unmarried partner code*************** //This step takes the longest time
*****************************************************

/*Equivalent to code for the married partner (codernPA), we create a code for unmarried partner in the same household (codernPNM). 
PNM stands for "Partner not married" */
 
	capture drop codernPNM
	bysort year ID_HH_C (CD_REL_HH_HD) : gen codernPNM=ID_DEMO_C[_N] if CD_REL_HH_HD==1 ///
	& CD_REL_HH_HD[_N]==24 & CD_REL_HH_HD[_n+1]!=2 ///
	& inlist(typmendet,"CoAs","CoAi","CoSs","HoAs","HoSs","Multi_Co","O_Co","Pluri") 

	bysort year ID_HH_C (CD_REL_HH_HD) : replace codernPNM=ID_DEMO_C[1] if CD_REL_HH_HD==24 ///
	 & CD_REL_HH_HD[1]==1 & ID_DEMO_C==codernPNM[1] & ///
	 inlist(typmendet,"CoAs","CoAi","CoSs","HoAs","HoSs","Multi_Co","O_Co","Pluri")

	*tab CD_REL_HH_HD if codernPNM!="", m
	*tab typmendet CD_CIV if codernPNM!="", m

	
*****************************************************
**# Bookmark #2 Couple code, married or not**********
*****************************************************

/* NB : Some people have their married partners in the household (codernPA) but appear unmarried, because of an incorrect information of the civil status, for example. The creation of the codecouple solves the problem */

	capture drop codecouple

// For married couples, the rule to create the code is to begin with the code of the partner who's first in the alphabetical order (codern>codernPA)

	bysort year ID_HH_C (CD_REL_HH_HD) : gen codecouple=ID_DEMO_C+ID_DEMO_PTNR_C if ///
	ID_DEMO_C>ID_DEMO_PTNR_C & ID_DEMO_C==ID_DEMO_PTNR_C[_n+1] & ID_DEMO_PTNR_C==ID_DEMO_C[_n+1] & CD_CIV==2 ///
	& CD_CIV[_n+1]==2

	bysort year ID_HH_C (CD_REL_HH_HD) : replace codecouple=ID_DEMO_PTNR_C+ID_DEMO_C if ///
	ID_DEMO_C<ID_DEMO_PTNR_C & ID_DEMO_C==ID_DEMO_PTNR_C[_n+1] & ID_DEMO_PTNR_C==ID_DEMO_C[_n+1] & CD_CIV==2 ///
	& CD_CIV[_n+1]==2

	forvalues x=2/30 {
	bysort year ID_HH_C (CD_REL_HH_HD) : replace codecouple=ID_DEMO_C+ID_DEMO_PTNR_C if ///
	ID_DEMO_C>ID_DEMO_PTNR_C & ID_DEMO_C==ID_DEMO_PTNR_C[_n+`x'] & ID_DEMO_PTNR_C==ID_DEMO_C[_n+`x'] & ///
	CD_CIV==2 & CD_CIV[_n+`x']==2
	}

	forvalues x=2/30 {
	bysort year ID_HH_C (CD_REL_HH_HD) : replace codecouple=ID_DEMO_PTNR_C+ID_DEMO_C if ///
	ID_DEMO_C<ID_DEMO_PTNR_C & ID_DEMO_C==ID_DEMO_PTNR_C[_n+`x'] & ID_DEMO_PTNR_C==ID_DEMO_C[_n+`x'] ///
	& CD_CIV==2 & CD_CIV[_n+`x']==2
	}

	forvalues x=1/30 {
	bysort year ID_HH_C (CD_REL_HH_HD) : replace codecouple=ID_DEMO_C+ID_DEMO_PTNR_C if ///
	ID_DEMO_C>ID_DEMO_PTNR_C & ID_DEMO_C[_n-`x']==ID_DEMO_PTNR_C & ID_DEMO_C==ID_DEMO_PTNR_C[_n-`x'] ///
	 & CD_CIV==2 & CD_CIV[_n-`x']==2
	}

	forvalues x=1/30 {
	bysort year ID_HH_C (CD_REL_HH_HD) : replace codecouple=ID_DEMO_PTNR_C+ID_DEMO_C if ///
	ID_DEMO_C<ID_DEMO_PTNR_C & ID_DEMO_C[_n-`x']==ID_DEMO_PTNR_C & ID_DEMO_C==ID_DEMO_PTNR_C[_n-`x'] ///
	 & CD_CIV==2 & CD_CIV[_n-`x']==2
	}

// For unmarried couples
	replace codecouple=ID_DEMO_C+codernPNM if ID_DEMO_C>codernPNM & codernPNM!="" & ///
	inlist(typmendet,"CoAs","CoAi","CoSs","HoAs","HoSs","Multi_Co","O_Co","Pluri") ///
	& codecouple==""
	replace codecouple=codernPNM+ID_DEMO_C if ID_DEMO_C<codernPNM & codernPNM!="" & ///
	inlist(typmendet,"CoAs","CoAi","CoSs","HoAs","HoSs","Multi_Co","O_Co","Pluri") ///
	& codecouple==""

/*
// if you want to create a code for married couples without 
// any potential partner in the household
gen codecouple_abs=codern+codernPA if codern>codernPA & codernPA!="" & ///
neciv==20 & codecouple==""

replace codecouple_abs=codernPA+codern if codern<codernPA & codernPA!="" ///
& neciv==20 & codecouple==""
*/

** NB : If you want to study collective institutions, you have to include a lot of loop to find back the partners

	compress
	
	//SAVE
	cd $outpath 
	save DM_womenpartner`val'_larger.dta, replace 					//ADJUST TO YEAR

	
*****************************************************
**# Bookmark #3 Partnership situation variable*******
*****************************************************

	capture drop couple //original code includes dt_bth_partner but I don't have that variable because it will be added in next line
	
// married couple
	gen couple=1 if codecouple!="" & ID_DEMO_PTNR_C!="" & CD_CIV==2 & codernPNM=="" 

// unmarried couple
	replace couple=2 if codecouple!="" & codernPNM!="" & couple==.

// married without any partner in the household
	replace couple=3 if codecouple=="" & ID_DEMO_PTNR_C!="" & CD_CIV==2 & couple==.

// no couple
	replace couple=9 if couple==.

	label define coupleb 1 "MAR" 2 "UNM" 3 "LAT" 9 "NOC" , modify
	label value couple coupleb

	*tab MS_AGE couple, row nofreq m
	*tab year couple, row nofreq m

compress 

** Creation of variables that use the code of the married or unmarried partner *
** Partner's birth year, sex, nationality, civil status
	local list dt_bth cd_sex CD_NATLTY CD_CIV

	foreach var of local list {
	bysort year ID_HH_C (codecouple) : ///
	gen `var'_partner=`var'[_n+1] if codecouple==codecouple[_n+1] & codecouple!=""
	bysort year ID_HH_C (codecouple) : ///
	replace `var'_partner=`var'[_n-1] if codecouple==codecouple[_n-1] & codecouple!=""
	}

	
*****************************************************
**# Bookmark #4 Union formation variable*************
******************************************************

** If an individual has zero cohabiting (married or not) partner in the household
** in t-1 and a partner in t, is it coded as an union formation.
** If single or married LAT in t-1 and married or unmarried co-resident 
** couple in t 

	capture drop form_couple 
	
	bysort ID_DEMO_C (year) : gen form_couple=1 if inlist(couple[_n-1],3,9) & ///
	inlist(couple,1,2) 

	** Partnered in t-1 and t but with a differnt partner
	bysort ID_DEMO_C (year) : replace form_couple=2 if inlist(couple[_n-1],1,2) ///
	& inlist(couple,1,2) & codecouple[_n-1]!=codecouple & codecouple!="" 

	replace form_couple=0 if form_couple==. 
	label def form_couple 1 "New, single" 2 "New, repartner"
	label val form_couple form_couple 

*NB: The number of union formations among "same-sex couples" is overestimated
/* "Solution" : create a category for same-sex union only :
replace form_couple=3 if form_couple==1 & sex==sexcjt */

** For partners who immigrate from abroad between two years and have ///
** no information in t-1, we derive partnership formation from their partner's 
** information
** If two partners are immigrating in the same year we do not capture them
	bysort codecouple year form_couple: gen problem=0 if codecouple!="" & ///
	inlist(form_couple,1,2) & inlist(form_couple[_n+1],1,2)
	bysort codecouple year: replace problem=1 if codecouple!="" & form_couple==0 ///
	& inlist(form_couple[_n+1],1,2)
	tab problem
	// you can assume that these individuals form a new couple
	replace form_couple=1 if problem==1
	drop problem

	//SAVE
	cd $outpath 
	save DM_womenpartner`val'_larger.dta, replace 					//ADJUST TO YEAR



/**************************************************************
********* Creation of a variable of 1st marriage *************
**************************************************************

capture drop first_marr
bysort codern (year) : gen first_marr=1 if couple==1 & inlist(couple[_n-1],2,9) ///
& year==1993 & acheciv==1992 & CD_CIV==2 & CD_CIV[_n-1]==1 & codecouple!=""
replace first_marr=0 if first_marr==.

** 1st marriage rate
tab MS_AGE first_marr if year==1993, row nofreq m					// adjust to the selected year

compress
cd $outpath
save partnership_form.dta, replace

*/


*****************************************************
**# Bookmark #5 Date of partnership formation********
*****************************************************


************************* Append the stock and flow ****************************
/*
We have 3 types of information for an individual between two years: 
*** a) The stock situation on the 1st of January 1991
*** b) The flow situation and all the moves between 1/1/91 & 1/1/92
*** c) The stock situation on the 1st of January 1992 
      (where we have the variable if there was a union formation during the year)
*/
	cd $outpath
	use DM_womenpartner`val'_larger.dta, clear					//ADJUST TO YEAR
	cd $flow
	append using DM_newflow`val'.dta						//ADJUST TO YEAR
	
	destring jnaiss, replace 

** We retrieve the time-invariant variables for the observations of the flow files
	local CHAR cd_sex anaiss mnaiss jnaiss
	foreach var of local CHAR {
	bysort ID_DEMO_C (year CD_REL_HH_HD) : replace `var'=`var'[_n-1] if `var'==. & `var'[_n-1]!=.
	}

*NB : Sex may change for transgender people that modify their sex at the civil state.
*NB : Some people appear only in the flow files, and not in the stock files 

*********** Creation of variables specific to the flow files
** Number and order of residential moves per year
	capture drop nmigyear
	bysort year ID_DEMO_C (mmig jmig) : gen nmigyear=_n if amig!=.

** Binary variable for a residential move btw two years
	recode nmigyear (0=0) (1/15=1), gen(chgres)

** Apply to the first observation line of the year (the stock file at 01/01)
	bysort ID_DEMO_C (year CD_REL_HH_HD) : replace chgres=1 if chgres[_n+1]==1

** NB : People with 3+ moves per year are very rare (<1%) --> 0.24% with FT dataset

****** Variable of position of moves for each individual during a year
** 1 = Situation on the 1/1/91
** 2 = Situation at the first move btw 91 and 92
** 3 = Situation at the 2nd move 
** ...
	capture drop nobs
	gen nobs=1 if CD_REL_HH_HD!=.
	bysort year ID_DEMO_C (tmig nmigyear) : replace nobs=nmigyear+1 if nmigyear!=.

	label define nobslab 1 "Stock 01/01" 2 "1st move" 3 "2nd move" 4 "3rd move" ///
	5 "4th move" 6 "5th move" 7 "6th move" 8 "7th move" 9 "8th move" 10 "9th move"
	label value nobs nobslab

******* Identify the last date of move and partnership formation
/* Date of partnership formation is considered to the last date of move 
** Multiple scenarios possible:
1) An individual is moving between two years and a couple formation is identified:
   select the last date of move for union formation
2) An individual is not moving between two years, yet forms a couple because
   a partner comes living in the household: retreive the information of the move 
   from the partner
3) Both individuals are moving between two years and a couple formation is 
   identified: when not moving at the same date, take the last move of a partner 
   to identify partnership formation
4) None of the individual is moving and still there is an union formation: 
   sometimes people are marrying and they were not identify as a couple in their 
   previous household, sometimes those cases may happen when someone is moving 
   out of the previous household and the new composition and n3link imply 
   the identification of an unmarried partner. It's a part of limitations of 
   the household configuration and partnership variable, which heavily rely 
   on the position occupied in the household.
*/

** Generate a variable with the date of the last move from previous year
	capture drop date_last
	bysort ID_DEMO_C (year nobs) : gen date_last=mdy(mmig[_n-1],jmig[_n-1],amig[_n-1]) ///
	if mmig[_n-1]!=. & _N==_n
	format date_last %tdDD.NN.YY

	sort ID_DEMO_C year nobs

** Identifying the date of partnership formation
	capture drop date_partner

** Situation 1)
	bysort ID_DEMO_C (year nobs) : gen date_partner=mdy(mmig[_n-1],jmig[_n-1],amig[_n-1]) ///
	if inlist(form_couple,1,2) & mmig[_n-1]!=. & ID_DEMO_C[_n-1]!=""

/* If you want to use separately month + day
bysort ID_DEMO_C (year nobs) : gen month_partner=mmig[_n-1] if inlist(form_couple,1,2) ///
& mmig[_n-1]!=. & ID_DEMO_C[_n-1]!=""
bysort ID_DEMO_C (year nobs) : gen day_partner=jmig[_n-1] if inlist(form_couple,1,2) ///
& jmig[_n-1]!=. & ID_DEMO_C[_n-1]!=""
*/

** Situation 2)
	bysort year (codecouple date_partner) : replace date_partner=date_partner[_n-1] ///
	if codecouple==codecouple[_n-1] & codecouple!="" & date_partner==.

/*
bysort year (codecouple month_partner) : replace month_partner=month_partner[_n-1] ///
if codecouple==codecouple[_n-1] & codecouple!="" & month_partner==.
bysort year (codecouple day_partner) : replace day_partner=day_partner[_n-1] ///
if codecouple==codecouple[_n-1] & codecouple!="" & day_partner==.
*/

** Situation 3)
	bysort year (codecouple date_partner) : replace date_partner=date_partner[_n+1] ///
	if codecouple==codecouple[_n+1] & codecouple!="" ///
	& date_partner<date_partner[_n+1]
	format date_partner %tdDD.NN.YY

	bysort year (codecouple date_partner) : gen problem2=1 if codecouple==codecouple[_n+1] ///
	& codecouple!="" & date_partner<date_partner[_n+1]

	
*****************************************************
**# Bookmark #6 Type of partnership formation********
*****************************************************

********************* Type of partnership formation, depending on who's moving :
	capture drop migform
// The individual is moving to a partner's home
	bysort year (codecouple) : gen migform=1 if codecouple==codecouple[_n+1] ///
	& date_last!=. & date_last[_n+1]==. & inlist(form_couple,1,2)
	bysort year (codecouple): replace migform=1 if codecouple==codecouple[_n-1] ///
	& date_last!=. & date_last[_n-1]==. & inlist(form_couple,1,2)

// The partner is moving to the individual's home
	bysort year (codecouple): replace migform=2 if codecouple==codecouple[_n+1] ///
	& date_last==. & date_last[_n+1]!=. & inlist(form_couple,1,2)
	bysort year (codecouple): replace migform=2 if codecouple==codecouple[_n-1] ///
	& date_last==. & date_last[_n-1]!=. & inlist(form_couple,1,2)

// Both are moving into a new home during the year
	bysort year (codecouple): replace migform=3 if codecouple==codecouple[_n+1] ///
	& date_last!=. & date_last[_n+1]!=. & inlist(form_couple,1,2)
	bysort year (codecouple): replace migform=3 if codecouple==codecouple[_n-1] ///
	& date_last!=. & date_last[_n-1]!=. & inlist(form_couple,1,2)

// None are moving
	bysort year (codecouple): replace migform=4 if codecouple==codecouple[_n+1] ///
	& date_last==. & date_last[_n+1]==. & inlist(form_couple,1,2)
	bysort year (codecouple): replace migform=4 if codecouple==codecouple[_n-1] ///
	& date_last==. & date_last[_n-1]==. & inlist(form_couple,1,2)

// Both are moving during the year but not at the same date 
	bysort year (codecouple): replace migform=5 if codecouple==codecouple[_n+1] ///
	& date_last!=date_last[_n+1] & date_last[_n+1]!=. & date_last!=. & inlist(form_couple,1,2)
	bysort year (codecouple): replace migform=5 if codecouple==codecouple[_n-1] ///
	& date_last!=date_last[_n-1] & date_last[_n-1]!=. & date_last!=. & inlist(form_couple,1,2)

	label define migformlab 1 "Ego moves" 2 "Partner moves" 3 "Both same date" ///
	4 "No moves" 5 "Both no same date"
	label value migform migformlab

	label variable tmig "Type of migration"
	label variable amig "Year of migration"
	label variable mmig "Month of migration"
	label variable jmig "Day of migration"
	label variable commig_dep "Commune of origin"
	label variable commig_arriv "Commune of destination"
	label variable nmigyear "Order of move during a year"
	label variable nobs "Order of the stock file + the move during a year"
	label variable chgres "Binary variable move or not during a year"
	label variable date_last "Date of the last migration (in t-1)"
	label variable date_partner "Date of partnership formation"
	label variable migform "Type of partnership formation (who's moving to whom)"

	compress

** Number of days difference btw the two partners when moving during the year 
** but not at the same time
	capture drop days_diff
	bysort year (codecouple) : gen days_diff=abs(date_last-date_last[_n+1]) if migform==5
	bysort year (codecouple) : replace days_diff=abs(date_last-date_last[_n-1]) ///
	if migform==5 & days_diff==.

	//SAVE
	cd $outpath 
	save DM_womenpartner`val'_larger.dta, replace 					//ADJUST TO YEAR

	*tab migform couple if migform!=., m

	
*****************************************************
**# Bookmark #7 Union dissolution********************
*****************************************************

** Same principles as for union formation 

** We just need to add the death information of the flow files - note: file already available in flow folder
** Creating a specific variable for people who die during the year and adding it to the database

	cd $flow
	merge m:1 ID_DEMO_C year using DM_deaths`val'.dta			//ADJUST TO YEAR
	keep if inlist(_merge,1,3)
	drop _merge

** Variable death partner 
	capture drop death_partner
	bysort year (codecouple) : gen death_partner=1 if death[_n+1]==1 & ///
	codecouple==codecouple[_n+1] & codecouple!=""
	bysort year (codecouple) : replace death_partner=1 if death[_n-1]==1 ///
	& codecouple==codecouple[_n-1] & codecouple!=""

** Variable date of death partner 
	capture drop datedeath_partner
	bysort year (codecouple) : gen datedeath_partner=date_death[_n+1] if ///
	death[_n+1]==1 & codecouple==codecouple[_n+1] & codecouple!=""
	bysort year (codecouple) : replace datedeath_partner=date_death[_n-1] if ///
	death[_n-1]==1 & codecouple==codecouple[_n-1] & codecouple!=""

	format datedeath_partner %tdDD.NN.YY

****** Creation of the union dissolution variable (during previous year)
** If married or unmarried co-resident couple in t-1 (1991) and single or married LAT in t (1992)
	capture drop end_couple
	bysort nobs ID_DEMO_C (year) : gen end_couple=1 if inlist(couple[_n-1],1,2) ///
	& inlist(couple,3,9) ///
	& CD_REL_HH_HD!=. & CD_REL_HH_HD[_n-1]!=. & death_partner[_n-1]!=1

** Union dissolution and Repartnering from one year to another
	bysort nobs ID_DEMO_C (year) : replace end_couple=2 if inlist(couple[_n-1],1,2) ///
	& inlist(couple,1,2) & codecouple[_n-1]!=codecouple & codecouple!="" ///
	& CD_REL_HH_HD!=. & CD_REL_HH_HD[_n-1]!=. & death_partner[_n-1]!=1

** Widowhood, single
	bysort nobs ID_DEMO_C (year) : replace end_couple=3 if inlist(couple[_n-1],1,2) ///
	& inlist(couple,3,9) & CD_REL_HH_HD!=. & CD_REL_HH_HD[_n-1]!=. & death_partner[_n-1]==1


** Widowhood, repartnered
	bysort nobs ID_DEMO_C (year) : replace end_couple=4 if inlist(couple[_n-1],1,2) ///
	& inlist(couple,1,2) & codecouple[_n-1]!=codecouple & codecouple!="" ///
	& CD_REL_HH_HD!=. & CD_REL_HH_HD[_n-1]!=. & death_partner[_n-1]==1

	replace end_couple=0 if end_couple==. & inlist(couple,1,2) & year==`valone'   //ADJUST TO YEAR+1?! Be careful with this.

	label def endcouplelab 0 "No End" 1 "End, single" 2 "End, repartner" ///
	3 "Widow, single" 4 "Widow,repartner"
	label val end_couple endcouplelab

	
*****************************************************
**# Bookmark #8 Type and date of union dissolution***
*****************************************************

********** Type of partnership dissolution, depending on who's moving 
//(ONLY FOR SEPARATION, NOT WIDOWHOOD) :
/*The date of the union dissolution is the date of the first move of an ego or
his/her partner*/

** Create a codecouple from the last year to have information on moves of the ex-partner
	capture drop codecouplen1
	bysort nobs ID_DEMO_C (year) : gen codecouplen1=codecouple[_n-1] 

** Create a variable for the move of the partner during the year
	capture drop date_first
	bysort ID_DEMO_C year (nobs) : gen date_first=mdy(mmig[_n+1],jmig[_n+1],year) ///
	if nobs[_n+1]==2

	format date_first %tdDD.NN.YY

	label variable date_first "Date of the first migration (btw t and t+1)"

** Move of the partner btw t and t+1
	capture drop move_partner
	bysort year (codecouple) : gen move_partner=1 if date_first[_n+1]!=. & ///
	codecouple==codecouple[_n+1] & codecouple!=""
	bysort year (codecouple) : replace move_partner=1 if date_first[_n-1]!=. & ///
	codecouple==codecouple[_n-1] & codecouple!=""

	label variable move_partner "Move of the (ex-)partner between t and t+1 (yes/no)"

** Date of the first move of the partner btw t and t+1
	capture drop datemove_partner
	bysort year (codecouple) : gen datemove_partner=date_first[_n+1] if ///
	date_first[_n+1]!=. & codecouple==codecouple[_n+1] & codecouple!=""
	bysort year (codecouple) : replace datemove_partner=date_first[_n-1] if ///
	date_first[_n-1]!=. & codecouple==codecouple[_n-1] & codecouple!=""

	format datemove_partner %tdDD.NN.YY

	label variable datemove_partner "Date of the first move of the (ex-)partner btw t and t+1"

	capture drop migend

// The individual is moving out and the ex-partner stays in the home
	bysort year (codecouplen1) : gen migend=1 if codecouplen1==codecouplen1[_n+1] ///
	& date_last!=. & date_last[_n+1]==. & inlist(end_couple,1,2)
	bysort year (codecouplen1) : replace migend=1 if codecouplen1==codecouplen1[_n-1] ///
	& date_last!=. & date_last[_n-1]==. & inlist(end_couple,1,2)

// The ex-partner is moving out and the individual stays home
	bysort year (codecouplen1) : replace migend=2 if codecouplen1==codecouplen1[_n+1] ///
	& date_last==. & date_last[_n+1]!=. & inlist(end_couple,1,2)
	bysort year (codecouplen1) : replace migend=2 if codecouplen1==codecouplen1[_n-1] ///
	& date_last==. & date_last[_n-1]!=. & inlist(end_couple,1,2)

// Both are moving out into a new home during the year
	bysort year (codecouplen1) : replace migend=3 if codecouplen1==codecouplen1[_n+1] ///
	& date_last!=. & date_last[_n+1]!=. & inlist(end_couple,1,2)
	bysort year (codecouplen1) : replace migend=3 if codecouplen1==codecouplen1[_n-1] ///
	& date_last!=. & date_last[_n-1]!=. & inlist(end_couple,1,2)

// None are moving
	bysort year (codecouplen1) : replace migend=4 if codecouplen1==codecouplen1[_n+1] ///
	& date_last==. & date_last[_n+1]==. & inlist(end_couple,1,2)
	bysort year (codecouplen1) : replace migend=4 if codecouplen1==codecouplen1[_n-1] ///
	& date_last==. & date_last[_n-1]==. & inlist(end_couple,1,2)

// Both are moving out during the year but not at the same date 
	bysort year (codecouplen1) : replace migend=5 if codecouplen1==codecouplen1[_n+1] ///
	& date_last!=date_last[_n+1] & date_last[_n+1]!=. & date_last!=. & inlist(end_couple,1,2)
	bysort year (codecouplen1) : replace migend=5 if codecouplen1==codecouplen1[_n-1] ///
	& date_last!=date_last[_n-1] & date_last[_n-1]!=. & date_last!=. & inlist(end_couple,1,2)

	tab migend if inlist(end_couple,1,2), m

************ For ex-partners not in the 1992 stock file
	bysort nobs ID_DEMO_C (year) : replace migend=1 if inlist(end_couple,1,2) & ///
	move_partner[_n-1]==. & date_last!=. & migend==.

	bysort nobs ID_DEMO_C (year) : replace migend=2 if inlist(end_couple,1,2) & ///
	move_partner[_n-1]==1 & date_last==. & migend==.

	bysort nobs ID_DEMO_C (year) : replace migend=3 if inlist(end_couple,1,2) & ///
	move_partner[_n-1]==1 & date_last!=. & datemove_partner[_n-1]==date_first[_n-1] ///
	& migend==.

	bysort nobs ID_DEMO_C (year) : replace migend=4 if inlist(end_couple,1,2) & ///
	move_partner[_n-1]==. & date_last==. & migend==.

	bysort nobs ID_DEMO_C (year) : replace migend=5 if inlist(end_couple,1,2) & ///
	move_partner[_n-1]==1 & date_last!=. & datemove_partner[_n-1]!=date_first[_n-1] ///
	& migend==.

	label define migendlab 1 "Ego moves" 2 "Ex-Partner moves" 3 "Both same date" ///
	4 "No moves" 5 "Both no same date"
	label value migend migendlab

	tab migend if inlist(end_couple,1,2), m

** None are moving : in most cases those this is an issue for complex households.
** More rare to move out at the exact date, because the registration depends on 
// the municipalities of destination, not the origins.

********** Date of partnership dissolution, no matter who moves
//(ONLY FOR SEPARATION, NOT WIDOWHOOD) :

	capture drop date_diss
	g date_diss = date_last if inlist(end_couple, 1, 2)
	bysort ID_DEMO_C (year nobs): replace date_diss = datemove_partner[_n-1] if inlist(end_couple, 1, 2) & date_diss==. & date_last==.
	format date_diss %tdDD.NN.YY


	label variable end_couple "Partnership dissolution during previous year"
	label variable date_diss "Date of partnership dissolution"
	label variable death_partner "Death of the partner btw t and t+1"
	label variable datedeath_partner "Date of death of the partner btw t and t+1"
	label variable migend "Type of partnership dissolution (who's moving out)"

	compress
	
/*checking missing dates 
	gen missform = 1 if (form_couple==1 | form_couple==2) & date_partner==.
	replace missform = 0 if (form_couple==1 | form_couple==2) & date_partner!=.
	tab missform
	egen missformtag = max(missform), by(ID_DEMO_C)
	br if missformtag==1

	
	gen missdiss = 1 if end_couple!=. & end_couple!=0 & date_end==.
	replace missdiss = 0 if end_couple!=. & end_couple!=0 & date_end!=.
	tab missdiss 
	egen missdisstag = max(missdiss), by(ID_DEMO_C)
	egen deathparttag = max(death_partner), by(ID_DEMO_C)
	replace missdiss = 0 if end_couple!=. & end_couple!=0 & date_end!=. & deathparttag==1   //not counting widows 
	br if missdisstag==1
*/	
	
	//SAVE
	cd $outpath 
	save DM_womenpartner`val'_larger.dta, replace 					//ADJUST TO YEAR



*****************************************************
**# Bookmark #9 Wide dataset ************************
*****************************************************

	cd $outpath
	use DM_womenpartner`val'_larger.dta, clear					  //ADJUST TO YEAR

	//Keeping only selected variables -- and now you're only interested in the women in your sample
	keep ID_DEMO_C year couple form_couple date_partner CD_CIV MS_AGE ///
	end_couple date_diss death_partner datedeath_partner codernPNM ID_DEMO_PTNR_C womsample
	
	drop if womsample!=1
	
	//I want a new variables for partner and couple in wide, then I want to put them all in one line 
	foreach x of varlist ID_DEMO_PTNR_C codernPNM couple {
		gen `x'_t = `x' if year==`val'					//ADJUST TO YEAR
		gen `x'_t1 = `x' if year==`val'+1				//ADJUST TO YEAR 
		}
	
	label values couple_t coupleb 
	label values couple_t1 coupleb 
	
	//One line of observation. 
	foreach x of varlist ID_DEMO_PTNR_C_t1 codernPNM_t1 couple_t1 {	
		forvalues y = 1/7 {
			bysort ID_DEMO_C: replace `x' = `x'[_n+`y'] if missing(`x') & !missing(`x'[_n+`y'])   
		}
	}
		
	//I just want one variable for partner whether married or not
	gen idpart_t = ID_DEMO_PTNR_C_t if ID_DEMO_PTNR_C_t!=""
	gen idpart_t1 = ID_DEMO_PTNR_C_t1 if ID_DEMO_PTNR_C_t1!=""
	replace idpart_t = codernPNM_t if ID_DEMO_PTNR_C_t=="" & codernPNM_t!="" 
	replace idpart_t1 = codernPNM_t1 if ID_DEMO_PTNR_C_t1=="" & codernPNM_t1!="" 
	
	//Making form_couple missing if coded as 0 -- for the code below to work 
	replace form_couple = . if form_couple==0
	
	//Assign values to 1st line of 2010 observation. 
	foreach x of varlist form_couple date_partner death_partner datedeath_partner end_couple date_diss {  
		forvalues y = 1/7 {
			bysort ID_DEMO_C: replace `x' = `x'[_n+`y'] if missing(`x') & !missing(`x'[_n+`y'])
		}
	}
			
	//New variable for dissolution including death of partner
	gen date_end = date_diss
	replace date_end = datedeath_partner if datedeath_partner!=.
	format date_end %tdDD.NN.YY
	
	order ID_DEMO_C couple_t couple_t1 idpart_t idpart_t1 form_couple end_couple ///
	      date_partner date_end date_diss datedeath_partner
	      
	      
	/*Correcting ID of new partners
	The code above assigns old partners to idpart_t1 when the person was married but 
	repartnered during the year. I correct this below */
	
		//First, I assign all codernpnm to first row 
		forvalues y = 1/7 {
			bysort ID_DEMO_C: replace codernPNM = codernPNM[_n+`y'] if missing(codernPNM) & !missing(codernPNM[_n+`y'])
		}
		
		//Replace new partner id if married to cohabiting repartner 
		replace idpart_t1=codernPNM_t1 if form_couple==2 & couple_t==1 ///
		        & couple_t1==2 & idpart_t1!="" & idpart_t1!=codernPNM_t1
			
		//Same but for cohabiting to married repartner 
		replace idpart_t=codernPNM_t if form_couple==2 & couple_t==2 ///
		        & couple_t1==1 & idpart_t!="" & idpart_t!=codernPNM_t

	
	//Keeping only 1st line of observations 
	bysort ID_DEMO_C: gen dup = cond(_N==1,0,_n) 
	tab dup
	br if dup>0
	drop if dup>1 
	
	isid ID_DEMO_C //now ID_DEMO_C is unique
	drop dup 
	
	//Checking missing 
	gen missform = 1 if (form_couple==1 | form_couple==2) & date_partner==.
	replace missform = 0 if (form_couple==1 | form_couple==2) & date_partner!=.
	tab missform
	gen missdiss = 1 if end_couple!=. & end_couple!=0 & date_end==.
	replace missdiss = 0 if end_couple!=. & end_couple!=0 & date_end!=.
	tab missdiss 

	tab couple_t couple_t1 if missform==1
	
	cd $outpath
	save DM_widewomenpartner`val'_larger.dta, replace 				//ADJUST TO YEAR


}
	
	
*****************************************************
**# Bookmark #10 Monthly, wide **********************
*****************************************************

forvalues p = 1995/2015 {

cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Partnership Files/" 
use DM_widewomenpartner`p'_larger.dta, clear 

	//making everything in long format -- partnership vars
	gen mform = month(date_partner) //month of union formation
	gen mdiss = month(date_end)    //month of union dissolution

	//monthly format for partner status and partner id
	forvalues x = 1/12 {
		gen partstat`x' = .
		gen idpart`x' = ""
	}

	//RESHAPE TO LONG 
	reshape long partstat idpart, i(ID_DEMO_C) j(month)

	//Working with partnership variables 
	//What is partnership -- either being married (LAT/otherwise) or being in a cohabiting partnership.
	//LAT is only captured for married.
	*****
	//SITCH 1 - no partner the whole year 
	replace partstat = 0 if couple_t==9 & couple_t1==9 & form_couple==.
	*****
	//SITCH 2 - same partner whole year (doesn't matter if LAT to MAR, MAR to LAT, or UNM to MAR)
	replace partstat = 1 if idpart_t!="" & idpart_t==idpart_t1 
	replace idpart = idpart_t if idpart_t!="" & idpart_t==idpart_t1 
	*****
	//SITCH 3 - from unpartnered to partnered during the year 
	gen notopar = 1 if couple_t==9 & (couple_t1==1 | couple_t1==2 | couple_t1==3) // NopartnerToPartner
	gen notopar2 = 1 if couple_t==. & (couple_t1==1 | couple_t1==2 | couple_t1==3) // NopartnerToPartner
		//3.1 - date of formation identified - partnered starting the month of formation regardless of date
		replace partstat = cond(notopar == 1 & month >= mform & mform != ., 1, ///
			           cond(notopar == 1 & month < mform & mform != ., 0, partstat))
		replace idpart = idpart_t1 if notopar == 1 & month >= mform & mform != .
		//3.2 - no info in t but formed couple in t1 with formation date 
		replace partstat = cond(notopar2 == 1 & month >= mform & mform != ., 1, ///
				   cond(notopar2 == 1 & month < mform & mform != ., 0, partstat))
		replace idpart = idpart_t1 if notopar2 == 1 & month >= mform & mform != .			
		//3.3 date of formation not identified - assume partnership started in JULY (month7) 
		replace partstat = 1 if notopar == 1 & mform == . & month > 6
		replace partstat = 0 if notopar == 1 & mform == . & month <= 6
		replace idpart = idpart_t1 if notopar == 1 & mform == . & month > 6
		//3.4 - no info in t, formed couple, no formation date -- assume midyear
		replace partstat = 1 if notopar2 == 1 & mform == . & month > 6
		replace partstat = 0 if notopar2 == 1 & mform == . & month <= 6
		replace idpart = idpart_t1 if notopar2 == 1 & mform == . & month > 6
	drop notopar notopar2
	*****
	//SITCH 4 - from partnered to unpartnered during the year 
	gen partono = 1 if couple_t1==9 & (couple_t==1 | couple_t==2 | couple_t==3) //PartneredToNopartner
		//4.1 - date of dissolution identified - no partner starting the month of formation regardless of date
		replace partstat = cond(partono == 1 & month >= mdiss & mdiss != ., 0, ///
				   cond(partono == 1 & month < mdiss & mdiss != ., 1, partstat))
		replace idpart = idpart_t if partono == 1 & month < mdiss & mdiss!= .
		//4.2 date of dissolution not identified - assume dissolution started in JULY (month7) 
		replace partstat = 0 if partono == 1 & mdiss == . & month > 6
		replace partstat = 1 if partono == 1 & mdiss == . & month <= 6
		replace idpart = idpart_t if partono == 1 & mform == . & month <= 6
	drop partono 
	*****
	//SITCH 5 - different partners during the year
	gen diffpart = 1 if idpart_t!=idpart_t1 & idpart_t!="" & idpart_t1!="" 
		//5.1 - date of formation and dissolution identified 
		replace partstat = cond(diffpart == 1 & month < mdiss & mdiss != . & mform!=., 1, ///
				   cond(diffpart == 1 & month >= mdiss & mdiss != .& mform!=., 0, partstat))
		recode partstat (0=1) if diffpart == 1 & month >= mform & mdiss!= . & mform!= .
		replace idpart = idpart_t if diffpart == 1 & partstat == 1 & month < mdiss & mdiss != . & mform != .
		replace idpart = idpart_t1 if diffpart == 1 & partstat == 1 & month >= mform & mdiss != . & mform != .
		//5.2 - date of formation only, no date of dissolution from prev -- assume dissolution happened previous month 
		replace partstat = 1 if diffpart == 1 & mdiss == . & mform!=. //assume partnered all year, but diff part
		replace idpart = idpart_t if diffpart == 1 & partstat == 1 & month < mform & mdiss == . & mform != .
		replace idpart = idpart_t1 if diffpart == 1 & partstat == 1 & month >= mform & mdiss == . & mform != .
		//5.3 - no date of formation or dissolution - midyear change
		replace partstat = 1 if diffpart == 1 & mdiss == . & mform == . 
		replace idpart = idpart_t if diffpart == 1 & partstat == 1 & mdiss == . & mform == . & month <= 6
		replace idpart = idpart_t1 if diffpart == 1 & partstat == 1 & mdiss == . & mform == . & month > 6
	drop diffpart 
	*****
	//SITCH 6 - no info on partner status in t1 -- assume same partner status as in t 
	gen missinfo = 1 if couple_t!=. & couple_t1==.
	replace partstat = 1 if missinfo == 1 & (couple_t==1 | couple_t==2 | couple_t==3)
	replace partstat = 0 if missinfo == 1 & couple_t==9 
	replace idpart = idpart_t if missinfo == 1 & partstat == 1
	drop missinfo
	*****
	//Run the codes for the first two again just to clean it up 
	replace partstat = 0 if couple_t==9 & couple_t1==9 & form_couple==.
	replace partstat = 0 if couple_t==9 & couple_t1==.
	replace partstat = 1 if idpart_t!="" & idpart_t==idpart_t1 
	replace idpart = idpart_t if idpart_t!="" & idpart_t==idpart_t1 

	//back to wide, then save 
	reshape wide partstat idpart, i(ID_DEMO_C) j(month)
	
	save DM_widewomenpartner`p'_larger.dta, replace 
	
}	
