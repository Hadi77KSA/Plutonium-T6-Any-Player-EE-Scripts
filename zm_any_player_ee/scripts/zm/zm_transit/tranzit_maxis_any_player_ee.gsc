#define MAXIS_1P_DEFAULT 1

#define CHECK_OVERRIDE(__str_override_name,__n_default_value,__var) \
	val = maps\mp\_utility::getDvarIntDefault( __str_override_name, __n_default_value ); \
	\
	if ( __var != val ) \
	{ \
		__var = val; \
		iPrintLn( __str_override_name, ": ", __var ); \
	} \
	\
	val = undefined;

#include common_scripts\utility;

init()
{
	if ( maps\mp\zombies\_zm_sidequests::is_sidequest_allowed( "zclassic" ) )
	{
		maps\mp\zombies\_zm_utility::onPlayerConnect_callback( ::msg );
		thread sidequest_main();
	}
}

msg()
{
	self endon( "disconnect" );
	flag_wait( "initial_players_connected" );
	self iPrintLn( "^2Any Player EE Mod ^5TranZit Maxis" );
}

sidequest_main()
{
	flag_wait( "start_zombie_round_logic" );
	waittillframeend;

	if ( level.richcompleted && level.maxcompleted )
	{
		return;
	}

	for (;;)
	{
		thread maxis_sidequest();
		flag_wait( "power_on" );
		flag_waitopen( "power_on" );
	}
}

maxis_sidequest()
{
	if ( flag( "power_on" ) || level.maxcompleted )
	{
		return;
	}

	thread watchTurbineUse();
	thread maxis_sidequest_c();
}

watchTurbineUse()
{
	level endon( "power_on" );
	level endon( "transit_sidequest_achieved" );
	currentValue = MAXIS_1P_DEFAULT;

	for (;;)
	{
		level waittill( "turbine_deployed" );
		CHECK_OVERRIDE( "any_player_ee_transit_maxis_1p", MAXIS_1P_DEFAULT, currentValue );

		if ( level.players.size <= currentValue )
		{
			waittillframeend;
			waittillframeend;
			level notify( "turbine_deployed" );
		}
	}
}

maxis_sidequest_c()
{
	flag_wait( "power_on" );
	flag_waitopen( "power_on" );
	level endon( "power_on" );
	level endon( "transit_sidequest_achieved" );

	for (;;)
	{
		level maps\mp\_utility::waittill_either( "turbine_deployed", "connected" );
		waittillframeend;

		if ( level.players.size <= maps\mp\_utility::getDvarIntDefault( "any_player_ee_transit_maxis_1p", MAXIS_1P_DEFAULT ) )
		{
			if ( isdefined( level.sq_progress["maxis"]["C_turbine_1"] ) )
			{
				if ( !isdefined( level.sq_progress["maxis"]["C_turbine_2"] ) )
				{
					level.sq_progress["maxis"]["C_turbine_2"] = level.sq_progress["maxis"]["C_turbine_1"];
				}
			}
			else if ( isdefined( level.sq_progress["maxis"]["C_turbine_2"] ) )
			{
				level.sq_progress["maxis"]["C_turbine_1"] = level.sq_progress["maxis"]["C_turbine_2"];
			}

			waittillframeend;
			waittillframeend;
		}
		else
		{
			if ( isdefined( level.sq_progress["maxis"]["C_turbine_1"] ) && !isdefined( level.sq_progress["maxis"]["C_screecher_1"] ) )
			{
				level.sq_progress["maxis"]["C_turbine_1"] = undefined;
			}
			else if ( isdefined( level.sq_progress["maxis"]["C_turbine_2"] ) && !isdefined( level.sq_progress["maxis"]["C_screecher_2"] ) )
			{
				level.sq_progress["maxis"]["C_turbine_2"] = undefined;
			}
		}
	}
}
