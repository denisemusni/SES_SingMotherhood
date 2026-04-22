
/*******************************************************************************************************************
The Changing Links Between Socioeconomic Status and Single Women's Entry Into Parenthood (Musni and Schnor, 2025)
********************************************************************************************************************/

/*********************************************************
DATA PREP FILE 5
April 2026
Preparing the income datasets (from IPCAL - Stabel)
*********************************************************/


//Directory, getting data 

	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Data Files for Analysis/"
    use "/mnt/DEMO_FAMILYTIES/d2021_092_ipcal_c.dta", clear
	save DM_incomedata_v2.dta, replace  						//local copy of IPCAL (income) file in my own folder


/* BOOKMARKS

	1 - income variable in quintiles
	2 - new income variable incorporating the RMMMG

*/
	
*****************************************************
**# Bookmark #1 Income variables in quintiles
*****************************************************	
	
	
//Merging with all available persons in the dataset and dropping other variables

	merge 1:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_basis_c.dta"
	gen yrborn = year(dt_bth)
	drop _merge cd_sex ID_DEMO_PAR_1_C ID_DEMO_PAR_2_C cd_cntry_bth cd_refnis_bth dt_bth ORDER_LtS_*
	compress 
	

//Making quintiles for household income 
//Note: the year of income declaration, reflects income in the year prior. So here, I already make the adjustment.


	//First, I have to make the values numeric/continuous. I do this by taking the midrange of the intervals.
	
	forvalues x = 2004/2005 { 
		local y = `x' + 1 						//adjustment
		gen hhinc`x' = .
		replace hhinc`x'  = 2500 if CAT_INC_HH_`y'=="[0;5000["
		replace hhinc`x'  = 7500 if CAT_INC_HH_`y'=="[5000;10000["
		replace hhinc`x'  = 12500 if CAT_INC_HH_`y'=="[10000;15000["
		replace hhinc`x'  = 17500 if CAT_INC_HH_`y'=="[15000;20000["
		replace hhinc`x'  = 22500  if CAT_INC_HH_`y'=="[20000;25000["
		replace hhinc`x'  = 27500 if CAT_INC_HH_`y'=="[25000;30000["
		replace hhinc`x'  = 32500 if CAT_INC_HH_`y'=="[30000;35000["
		replace hhinc`x'  = 37500 if CAT_INC_HH_`y'=="[35000;40000["
		replace hhinc`x'  = 40000 if CAT_INC_HH_`y'=="[40000; MAX]"	
		xtile hhquint`x' = hhinc`x', nq(5)
	}

	forvalues x = 2006/2009 { 
		local y = `x' + 1 
		gen hhinc`x' = .
		replace hhinc`x'  = 2500 if CAT_INC_HH_`y'=="[0;5000["
		replace hhinc`x'  = 7500 if CAT_INC_HH_`y'=="[5000;10000["
		replace hhinc`x'  = 12500 if CAT_INC_HH_`y'=="[10000;15000["
		replace hhinc`x'  = 17500 if CAT_INC_HH_`y'=="[15000;20000["
		replace hhinc`x'  = 22500  if CAT_INC_HH_`y'=="[20000;25000["
		replace hhinc`x'  = 27500 if CAT_INC_HH_`y'=="[25000;30000["
		replace hhinc`x'  = 32500 if CAT_INC_HH_`y'=="[30000;35000["
		replace hhinc`x'  = 37500 if CAT_INC_HH_`y'=="[35000;40000["		
		replace hhinc`x'  = 42500 if CAT_INC_HH_`y'=="[40000;45000["
		replace hhinc`x'  = 45000 if CAT_INC_HH_`y'=="[45000; MAX]"	
		xtile hhquint`x' = hhinc`x', nq(5)
	}
	
	forvalues x = 2010/2014 { 
		local y = `x' + 1
		gen hhinc`x' = .
		replace hhinc`x'  = 2500 if CAT_INC_HH_`y'=="[0;5000["
		replace hhinc`x'  = 7500 if CAT_INC_HH_`y'=="[5000;10000["
		replace hhinc`x'  = 12500 if CAT_INC_HH_`y'=="[10000;15000["
		replace hhinc`x'  = 17500 if CAT_INC_HH_`y'=="[15000;20000["
		replace hhinc`x'  = 22500  if CAT_INC_HH_`y'=="[20000;25000["
		replace hhinc`x'  = 27500 if CAT_INC_HH_`y'=="[25000;30000["
		replace hhinc`x'  = 32500 if CAT_INC_HH_`y'=="[30000;35000["
		replace hhinc`x'  = 37500 if CAT_INC_HH_`y'=="[35000;40000["		
		replace hhinc`x'  = 42500 if CAT_INC_HH_`y'=="[40000;45000["
		replace hhinc`x'  = 47500 if CAT_INC_HH_`y'=="[45000;50000["
		replace hhinc`x'  = 50000 if CAT_INC_HH_`y'=="[50000; MAX]"	
		xtile hhquint`x' = hhinc`x', nq(5)
	}
	
	forvalues x = 2015/2017 { 
		local y = `x' + 1
		gen hhinc`x' = .
		replace hhinc`x'  = 2500 if CAT_INC_HH_`y'=="[0;5000["
		replace hhinc`x'  = 7500 if CAT_INC_HH_`y'=="[5000;10000["
		replace hhinc`x'  = 12500 if CAT_INC_HH_`y'=="[10000;15000["
		replace hhinc`x'  = 17500 if CAT_INC_HH_`y'=="[15000;20000["
		replace hhinc`x'  = 22500  if CAT_INC_HH_`y'=="[20000;25000["
		replace hhinc`x'  = 27500 if CAT_INC_HH_`y'=="[25000;30000["
		replace hhinc`x'  = 32500 if CAT_INC_HH_`y'=="[30000;35000["
		replace hhinc`x'  = 37500 if CAT_INC_HH_`y'=="[35000;40000["		
		replace hhinc`x'  = 42500 if CAT_INC_HH_`y'=="[40000;45000["
		replace hhinc`x'  = 47500 if CAT_INC_HH_`y'=="[45000;50000["
		replace hhinc`x'  = 52500 if CAT_INC_HH_`y'=="[50000;55000["
		replace hhinc`x'  = 55000 if CAT_INC_HH_`y'=="[55000; MAX]"	
		xtile hhquint`x' = hhinc`x', nq(5)
	}
	
	compress 

	

//Making quintiles for individual income 

	forvalues x = 2004/2005 {
		local y = `x' + 1
		gen indinc`x' = .
		replace indinc`x'  = 2500 if CAT_INC_PERS_`y'=="[0;5000["
		replace indinc`x'  = 7500 if CAT_INC_PERS_`y'=="[5000;10000["
		replace indinc`x'  = 12500 if CAT_INC_PERS_`y'=="[10000;15000["
		replace indinc`x'  = 17500 if CAT_INC_PERS_`y'=="[15000;20000["
		replace indinc`x'  = 22500  if CAT_INC_PERS_`y'=="[20000;25000["
		replace indinc`x'  = 27500 if CAT_INC_PERS_`y'=="[25000;30000["
		replace indinc`x'  = 32500 if CAT_INC_PERS_`y'=="[30000;35000["
		replace indinc`x'  = 37500 if CAT_INC_PERS_`y'=="[35000;40000["
		replace indinc`x'  = 40000 if CAT_INC_PERS_`y'=="[40000; MAX]"	
		xtile indquint`x' = indinc`x', nq(5)
	}

	forvalues x = 2006/2010 { 
		local y = `x' + 1
		gen indinc`x' = .
		replace indinc`x'  = 2500 if CAT_INC_PERS_`y'=="[0;5000["
		replace indinc`x'  = 7500 if CAT_INC_PERS_`y'=="[5000;10000["
		replace indinc`x'  = 12500 if CAT_INC_PERS_`y'=="[10000;15000["
		replace indinc`x'  = 17500 if CAT_INC_PERS_`y'=="[15000;20000["
		replace indinc`x'  = 22500  if CAT_INC_PERS_`y'=="[20000;25000["
		replace indinc`x'  = 27500 if CAT_INC_PERS_`y'=="[25000;30000["
		replace indinc`x'  = 32500 if CAT_INC_PERS_`y'=="[30000;35000["
		replace indinc`x'  = 37500 if CAT_INC_PERS_`y'=="[35000;40000["		
		replace indinc`x'  = 42500 if CAT_INC_PERS_`y'=="[40000;45000["
		replace indinc`x'  = 45000 if CAT_INC_PERS_`y'=="[45000; MAX]"	
		xtile indquint`x' = indinc`x', nq(5)
	}
	
	
	forvalues x = 2011/2014 { 
		local y = `x' + 1
		gen indinc`x' = .
		replace indinc`x'  = 2500 if CAT_INC_PERS_`y'=="[0;5000["
		replace indinc`x'  = 7500 if CAT_INC_PERS_`y'=="[5000;10000["
		replace indinc`x'  = 12500 if CAT_INC_PERS_`y'=="[10000;15000["
		replace indinc`x'  = 17500 if CAT_INC_PERS_`y'=="[15000;20000["
		replace indinc`x'  = 22500  if CAT_INC_PERS_`y'=="[20000;25000["
		replace indinc`x'  = 27500 if CAT_INC_PERS_`y'=="[25000;30000["
		replace indinc`x'  = 32500 if CAT_INC_PERS_`y'=="[30000;35000["
		replace indinc`x'  = 37500 if CAT_INC_PERS_`y'=="[35000;40000["		
		replace indinc`x'  = 42500 if CAT_INC_PERS_`y'=="[40000;45000["
		replace indinc`x'  = 47500 if CAT_INC_PERS_`y'=="[45000;50000["
		replace indinc`x'  = 50000 if CAT_INC_PERS_`y'=="[50000; MAX]"	
		xtile indquint`x' = indinc`x', nq(5)
	}
	
	forvalues x = 2015/2017 { 
		local y = `x' + 1
		gen indinc`x' = .
		replace indinc`x'  = 2500 if CAT_INC_PERS_`y'=="[0;5000["
		replace indinc`x'  = 7500 if CAT_INC_PERS_`y'=="[5000;10000["
		replace indinc`x'  = 12500 if CAT_INC_PERS_`y'=="[10000;15000["
		replace indinc`x'  = 17500 if CAT_INC_PERS_`y'=="[15000;20000["
		replace indinc`x'  = 22500  if CAT_INC_PERS_`y'=="[20000;25000["
		replace indinc`x'  = 27500 if CAT_INC_PERS_`y'=="[25000;30000["
		replace indinc`x'  = 32500 if CAT_INC_PERS_`y'=="[30000;35000["
		replace indinc`x'  = 37500 if CAT_INC_PERS_`y'=="[35000;40000["		
		replace indinc`x'  = 42500 if CAT_INC_PERS_`y'=="[40000;45000["
		replace indinc`x'  = 47500 if CAT_INC_PERS_`y'=="[45000;50000["
		replace indinc`x'  = 52500 if CAT_INC_PERS_`y'=="[50000;55000["
		replace indinc`x'  = 55000 if CAT_INC_PERS_`y'=="[55000; MAX]"	
		xtile indquint`x' = indinc`x', nq(5)
	}
	
	compress 
	
	
//Renaming variables 

	rename CAT_INC_HH_* hhincome* 
	rename CAT_INC_PERS_* indincome* 
	

//Calculating the mean of household and individual income. Note: adjusted according to year, income data is available for 2004 to 2017

	egen meanquint = rowmean(hhquint2004 hhquint2005 hhquint2006 hhquint2007 hhquint2008 hhquint2009 hhquint2010 hhquint2011 ///
	hhquint2012 hhquint2013 hhquint2014 hhquint2015 hhquint2016 hhquint2017 hhquint2017)
	
	egen indmeanquint = rowmean(indquint2004 indquint2005 indquint2006 indquint2007 indquint2008 indquint2009 indquint2010 indquint2011 ///
	indquint2012 indquint2013 indquint2014 indquint2015 indquint2016 indquint2017)
	
	
//Creating proxy variable for unemployment if income is below a certain threshold

	forvalues x = 2004/2017 {
		gen employ`x' = 0 if indinc`x' == 2500 & indinc`x' != . 
		replace employ`x' = 1 if indinc`x' > 2500 & indinc`x' != .
	}


*********************************************************************************************************
**# Bookmark #2 New income variables that incorporate the revenu minimum mensuel moyen garanti (RMMMG)
*********************************************************************************************************

	use "/home/dmusni/PAPER 1 - FamTies, SES singmom/Data Files for Analysis/DM_incomedata_v2.dta", clear 
	
//Note: Until 2007 --> 10000-15000 range contains revenu minimum mensuel moyen garanti (RMMMG) - 12500 midpoint
//Note: 2008 onwards --> 15000-20000 range contains RMMMG - 17500 midpoint	
//Note: I already adjusted the income to reflect the corresponding year (y-1 from year of reporting)
	
//Make a variable where "moderate income" includes the RMMMG, then everything else is categorical 	
//I keep the lowest category the 0-5000 as a variable that could reflect unemployment 
	
	forvalues x = 2004/2005 {
		gen indinc2_`x' = .
		local y = `x' + 1
		replace indinc2_`x' = 1 if indincome`y'=="[0;5000["
		replace indinc2_`x' = 2 if indincome`y'=="[5000;10000["
		replace indinc2_`x' = 3 if indincome`y'=="[10000;15000["  //includes RMMMG
		replace indinc2_`x' = 3 if indincome`y'=="[15000;20000["
		replace indinc2_`x' = 4 if indincome`y'=="[20000;25000["
		replace indinc2_`x' = 4 if indincome`y'=="[25000;30000["
		replace indinc2_`x' = 4 if indincome`y'=="[30000;35000["
		replace indinc2_`x' = 5 if indincome`y'=="[35000;40000["
		replace indinc2_`x' = 5 if indincome`y'=="[40000; MAX]"	
	}

	
	forvalues x = 2006/2007 { 
		gen indinc2_`x' = .
		local y = `x' + 1
		replace indinc2_`x' = 1 if indincome`y'=="[0;5000["
		replace indinc2_`x' = 2 if indincome`y'=="[5000;10000["
		replace indinc2_`x' = 3 if indincome`y'=="[10000;15000["  //includes RMMMG
		replace indinc2_`x' = 3 if indincome`y'=="[15000;20000["
		replace indinc2_`x' = 4  if indincome`y'=="[20000;25000["
		replace indinc2_`x' = 4 if indincome`y'=="[25000;30000["
		replace indinc2_`x' = 4 if indincome`y'=="[30000;35000["
		replace indinc2_`x' = 5 if indincome`y'=="[35000;40000["
		replace indinc2_`x' = 5 if indincome`y'=="[40000;45000["
		replace indinc2_`x'  = 5 if indincome`y'=="[45000; MAX]"	
	}
	
	forvalues x = 2008/2010 {
		gen indinc2_`x' = .
		local y = `x' + 1
		replace indinc2_`x' = 1 if indincome`y'=="[0;5000["
		replace indinc2_`x' = 2 if indincome`y'=="[5000;10000["
		replace indinc2_`x' = 2 if indincome`y'=="[10000;15000["  
		replace indinc2_`x' = 3 if indincome`y'=="[15000;20000["  //includes RMMMG
		replace indinc2_`x' = 3  if indincome`y'=="[20000;25000["
		replace indinc2_`x' = 4 if indincome`y'=="[25000;30000["
		replace indinc2_`x' = 4 if indincome`y'=="[30000;35000["
		replace indinc2_`x' = 4 if indincome`y'=="[35000;40000["
		replace indinc2_`x' = 5 if indincome`y'=="[40000;45000["
		replace indinc2_`x'  = 5 if indincome`y'=="[45000; MAX]"	
	}
	
	
	forvalues x = 2011/2014 { 
		local y = `x' + 1
		gen indinc2_`x' = .
		replace indinc2_`x' = 1 if indincome`y'=="[0;5000["
		replace indinc2_`x' = 2 if indincome`y'=="[5000;10000["
		replace indinc2_`x' = 2 if indincome`y'=="[10000;15000["
		replace indinc2_`x' = 3 if indincome`y'=="[15000;20000[" //includes RMMMG
		replace indinc2_`x' = 3  if indincome`y'=="[20000;25000["
		replace indinc2_`x' = 4 if indincome`y'=="[25000;30000["
		replace indinc2_`x' = 4 if indincome`y'=="[30000;35000["
		replace indinc2_`x' = 4 if indincome`y'=="[35000;40000["
		replace indinc2_`x' = 5 if indincome`y'=="[40000;45000["
		replace indinc2_`x'  = 5 if indincome`y'=="[45000;50000["	
		replace indinc2_`x'  = 5 if indincome`y'=="[50000; MAX]"	
	}
	
	
	forvalues x = 2015/2017 { 
		local y = `x' + 1
		gen indinc2_`x' = .
		replace indinc2_`x' = 1 if indincome`y'=="[0;5000["
		replace indinc2_`x' = 2 if indincome`y'=="[5000;10000["
		replace indinc2_`x' = 2 if indincome`y'=="[10000;15000["
		replace indinc2_`x' = 3 if indincome`y'=="[15000;20000[" //includes RMMMG
		replace indinc2_`x' = 3  if indincome`y'=="[20000;25000["
		replace indinc2_`x' = 4 if indincome`y'=="[25000;30000["
		replace indinc2_`x' = 4 if indincome`y'=="[30000;35000["
		replace indinc2_`x' = 4 if indincome`y'=="[35000;40000["
		replace indinc2_`x' = 5 if indincome`y'=="[40000;45000["
		replace indinc2_`x'  = 5 if indincome`y'=="[45000;50000["	
		replace indinc2_`x'  = 5 if indincome`y'=="[50000;55000["	
		replace indinc2_`x'  = 5 if indincome`y'=="[55000; MAX]"	
	}
	
	egen meanindinc_pre2004 = rowmean(indinc2004 indinc2005 indinc2006 indinc2007)   //mean income to mfill in missing
	recode meanindinc_pre2004 (0/5000 = 1) (5001/10000 = 2) (10001/20000 = 3) (20001/35000 = 4) (35001/45000 = 5)
	
	egen meanindinc_post = rowmean(indinc2008 indinc2009 indinc2010 indinc2011 indinc2012 indinc2013 indinc2014 indinc2015)  
	recode meanindinc_post (0/5000 = 1) (5001/15000 = 2) (15001/25000 = 3) (25001/40000 = 4) (40001/60000 = 5)
	  
	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Data Files for Analysis/"  
	save DM_incomedata_v2.dta, replace  					

	/*	Income guaranteed revenue
	Date		 Monthly 	 Yearly 
	1-May-24	 2,029.88 	 24,358.56 
	1-Apr-22	 1,806.16 	 21,673.92 
	15-Jul-21	 1,625.72 	 19,508.64 
	10-Oct-08	 1,387.49 	 16,649.88 
	30-Mar-07	 1,283.91 	 15,406.92 
	13-Jul-93	 1,012.47 	 12,149.64 
	*/
	
//Adding the population's main income source

	merge 1:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/d2021_092_ipcal_c.dta", keepusing (ORDER_LtS_*)
	
	//extracting string variables 
	forvalues x = 2004/2017 {
		local y = `x' + 1
		gen incrank`x' = substr(ORDER_LtS_`y',1,3)
		
	}
	
	label define incrank 1 "prof act" 2 "real est" 3 "mov prop" 4 "varied"
	
	forvalues x = 2004/2017 {
		replace incrank`x' = "1" if incrank`x' == "PRO"    //professional activities 
		replace incrank`x' = "2" if incrank`x' == "EST"    //real estate 
		replace incrank`x' = "3" if incrank`x' == "MOV"    //movable property
		replace incrank`x' = "4" if incrank`x' == "VAR"    //varied 
		encode incrank`x', gen(incomerank`x')
		label values incomerank`x' incrank
	}

	
	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Data Files for Analysis/"  
	save DM_incomedata_v3.dta, replace  					

	
	
	

