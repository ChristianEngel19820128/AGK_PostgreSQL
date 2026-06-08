
// Project: postgresql 
// Created: 25-03-08

// show all errors

SetErrorMode(2)

// set window properties
SetWindowTitle( "postgresql" )
SetWindowSize( 640, 800, 0 )
SetWindowAllowResize( 0 ) // allow the user to resize the window

// set display properties
SetVirtualResolution( 640, 800 ) // doesn't have to match the window
SetOrientationAllowed( 0, 0, 1, 1 ) // allow both portrait and landscape on mobile devices
SetSyncRate( 15, 0 ) // 30fps instead of 60 to save battery
SetScissor( 0,0,0,0 ) // use the maximum available screen space, no black borders
UseNewDefaultFonts( 1 )

#option_explicit

#constant KEY_ESCAPE 27

#include "lib_postgresql.agc"

local Data as TConnectionData
local Ready as integer
local SQL as string

// use default data
PSQL_ConnectionDataSet(Data,"",0,"","","",0,0)

PSQL_MsgLogAdd(Data.MsgLog,"Test try to connect to PSQL Server 16 via TCP/IP with trusted User")
PSQL_MsgLogAdd(Data.MsgLog,"Accept only ASCII Code .. at the moment")
PSQL_MsgLogAdd(Data.MsgLog,"User: " + Data.User)
if Len(Data.Password) = 0 then PSQL_MsgLogAdd(Data.MsgLog,"No Password")
PSQL_MsgLogAdd(Data.MsgLog,"Begin ..")

if PSQL_SocketOpen(Data) = 1
	if PSQL_SendStartupMessage(Data) = 1
		Ready = PSQL_ResponseWorker(Data)
		if Ready
			SQL = "SELECT test from test"
			if PSQL_SendSQLQuery(Data,SQL) = 1
				PSQL_MsgLogAdd(Data.MsgLog,SQL)
			endif
			//SQL = "update test set test = 'Hello from the PostgreSQL Server';"
		endif
	endif
endif

local Ende = 0
while Ende = 0	
	
	PSQL_ResponseWorker(Data)
	
	PSQL_MsgLogShow(Data.MsgLog)

	If GetRawKeyPressed(KEY_ESCAPE) Then Ende = 1

endwhile

PSQL_SocketClose(Data)
	
	