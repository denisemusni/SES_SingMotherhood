
/*******************************************************************************************************************
The Changing Links Between Socioeconomic Status and Single Women's Entry Into Parenthood (Musni and Schnor, 2025)
********************************************************************************************************************/

/**********************************************************
DATA PREP FILE 3
April 2026
Creating datasets with deaths and migrations 
(important step for tracking union formations and dissolutions)

Follows work by Damiens et al., 2024
https://doi.org/10.14428/rqj2023.11.01.02
**********************************************************/


//Directories setup 

	global famties 	`""/mnt/DEMO_FAMILYTIES/""'  					
	global outpath 	`""/home/dmusni/PAPER 1 - FamTies, SES singmom/Flow Files with TMig/""'  	       	

	
*****************************************************
**# Bookmark #1 Migrations
*****************************************************	
	
** First, we need to clear the flow files and create information that sum up the 
** municipalities of origin and destination, and the type of moves.
** We will mainly work on the "t_2021_092_int_mig_inter_c.dta" file, and we will adding
** international emigration, immigration and intra-municipal moves
	
	cd $famties 
	use t_2021_092_int_mig_inter_c.dta, clear 
	gen tmig=1
	cd $outpath
	save DM_flow_inter.dta, replace

	cd $famties 
	use t_2021_092_int_mig_intra_c.dta, clear
	gen tmig=2
	cd $outpath
	save DM_flow_intra.dta, replace

	cd $famties 
	use t_2021_092_tf_emigration_c.dta, clear
	gen tmig=3
	cd $outpath
	save DM_flow_emigration.dta, replace

	cd $famties 
	use t_2021_092_tf_immigration_c.dta, clear
	cd $outpath
	gen tmig=4
	save DM_flow_immigration.dta, replace

	cd $outpath 
	use DM_flow_inter.dta, clear 
	append using DM_flow_intra.dta
	append using DM_flow_emigration.dta
	append using DM_flow_immigration.dta

	lab def tmig 1"internal migration" 2"intramunicipal migration" 3"emigration (international)" 4"immigration (international)"
	lab val tmig tmig

** Commune of origin, for internal migration, emigration
	gen commig_dep="" 
// Code of the municipality of departure if between municipality migration (internal)
	replace commig_dep=CD_REFNIS if tmig==1
// code of the municipality of departue if international emigration.
	replace commig_dep=CD_REFNIS if tmig==3


** Commune of destination, for internal migration, international immigration, 
** intracommunal migration
	gen commig_arriv=""
	replace commig_arriv=CD_REFNIS_D if tmig==1
	replace commig_arriv=CD_REFNIS if tmig==4

** I label the variables
	lab var commig_dep "Municipality of origin"
	lab var commig_arriv "Municipality of destination"
	lab var tmig "type of migration"

	sort  ID_DEMO_C

** The date of the event is in day-month-year format
** keep only the year to select the period of observation
	gen amig=year(DT_REFDATE)
	gen mmig=month(DT_REFDATE)
	gen jmig=day(DT_REFDATE)
	gen year=amig

** As we obtain all the information we want of the initial variables, 
** we may delete them
	drop CD_REFNIS CD_REFNIS_D
	save DM_allmig.dta, replace 

*save for years of interest

	forvalues x = 1995/2015 {
		cd $outpath
		use DM_allmig.dta, clear 
		keep if amig==`x'
		save DM_newflow`x'.dta, replace
	}
						
*****************************************************
**# Bookmark #2 Deaths
*****************************************************
		
		cd $famties 
		use t_2021_092_tf_death_c.dta, clear
		gen year=year(DT_REFDATE)
		gen mmig=month(DT_REFDATE)
		gen jmig=day(DT_REFDATE)
		destring year, replace
		gen date_death=mdy(mmig,jmig,year)
		format date_death %tdDD.NN.YY
		gen death=1
		label variable death "Death during the year"
		keep death date_death year ID_DEMO_C
		
		cd $outpath 
		save DM_alldeath.dta, replace 

	forvalues x = 1995/2015 {
		cd $outpath 
		use DM_alldeath.dta, clear
		keep if year==`x'									
		save DM_deaths`x'.dta, replace     
	}
	
