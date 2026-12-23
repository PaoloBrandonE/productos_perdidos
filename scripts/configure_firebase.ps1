param()
$ErrorActionPreference='Stop'
$projectRoot=Split-Path $PSScriptRoot -Parent
Push-Location $projectRoot
try {
  function Invoke-Firebase([string[]]$Arguments) {
    $cached=Join-Path $projectRoot 'work/firebase-cli/node_modules/firebase-tools/lib/bin/firebase.js'
    if(Test-Path -LiteralPath $cached){
      $output=& node $cached @Arguments --json
    }else{
      $output=& npx.cmd --yes firebase-tools @Arguments --json
    }
    if($LASTEXITCODE -ne 0){throw 'Firebase CLI falló. Revisa firebase login y tus permisos.'}
    $response=($output -join [Environment]::NewLine)|ConvertFrom-Json
    if($response.status -ne 'success'){throw 'No se pudo obtener la configuración Firebase.'}
    return $response.result
  }
  $project='objetos-perdidos-a8668'
  $web=Invoke-Firebase @('apps:sdkconfig','WEB',
    '1:423841914292:web:bb55a08852a52d8483a6e1','--project',$project)
  $android=Invoke-Firebase @('apps:sdkconfig','ANDROID',
    '1:423841914292:android:4c82dbcc2151d33a83a6e1','--project',$project)
  $native=$android.fileContents|ConvertFrom-Json
  $localPath=Join-Path $projectRoot 'config/dev.local.json'
  $settings=if(Test-Path -LiteralPath $localPath){
    Get-Content -LiteralPath $localPath -Raw|ConvertFrom-Json
  }else{[PSCustomObject]@{}}
  $values=@{
    FIREBASE_PROJECT_ID=$project
    FIREBASE_APP_ID=$web.sdkConfig.appId
    FIREBASE_API_KEY=$web.sdkConfig.apiKey
    FIREBASE_ANDROID_APP_ID=$native.client[0].client_info.mobilesdk_app_id
    FIREBASE_ANDROID_API_KEY=$native.client[0].api_key[0].current_key
  }
  foreach($entry in $values.GetEnumerator()){
    $settings|Add-Member -NotePropertyName $entry.Key -NotePropertyValue $entry.Value -Force
  }
  if(-not $settings.PSObject.Properties['FIREBASE_EMULATOR_HOST']){
    $settings|Add-Member -NotePropertyName FIREBASE_EMULATOR_HOST -NotePropertyValue ''
  }
  [IO.File]::WriteAllText($localPath,($settings|ConvertTo-Json),[Text.UTF8Encoding]::new($false))
  [IO.File]::WriteAllText((Join-Path $projectRoot 'android/app/google-services.json'),
    $android.fileContents,[Text.UTF8Encoding]::new($false))
  Write-Host 'Configuración local de Android y Web guardada. Sus valores no se imprimen ni se versionan.'
} finally { Pop-Location }