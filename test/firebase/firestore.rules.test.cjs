const {test,before,after}=require('node:test');
const fs=require('node:fs');
const path=require('node:path');
const {initializeTestEnvironment,assertSucceeds,assertFails}=require('@firebase/rules-unit-testing');
const {doc,setDoc,getDoc,updateDoc,deleteDoc,collection,getDocs,query,where,
  orderBy,limit,Timestamp}=require('firebase/firestore');
const {initializeApp,deleteApp}=require('firebase/app');
const {getAuth,connectAuthEmulator,createUserWithEmailAndPassword,
  signOut,signInWithEmailAndPassword,deleteUser}=require('firebase/auth');
const {getFirestore,connectFirestoreEmulator}=require('firebase/firestore');
let env;
const projectId='demo-objetos-perdidos';
const record=(authorId='owner',status='pending')=>({
  authorId,title:'Mochila',description:'Objeto de prueba',kind:'lost',status,
  createdAt:Timestamp.now(),place:'Biblioteca',category:'Accesorios',
  contact:'Prueba local',imageBase64:'',
});
before(async()=>{
  env=await initializeTestEnvironment({projectId,firestore:{host:'127.0.0.1',port:8080,
    rules:fs.readFileSync(path.join(__dirname,'../../firestore.rules'),'utf8')}});
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async context=>{
    const db=context.firestore();
    await setDoc(doc(db,'users','admin'),{displayName:'Admin',email:'admin@example.invalid',role:'admin'});
    await setDoc(doc(db,'users','owner'),{displayName:'Owner',email:'owner@example.invalid',role:'user'});
    await setDoc(doc(db,'publications','active'),record('owner','approved'));
    await setDoc(doc(db,'publications','private'),record());
    await setDoc(doc(db,'announcements','public'),{
      title:'Evento',body:'Prueba',published:true,publishedAt:Timestamp.now()});
    await setDoc(doc(db,'announcements','draft'),{
      title:'Borrador',body:'Prueba',published:false,publishedAt:Timestamp.now()});
  });
});
after(async()=>{if(env)await env.cleanup();});
test('Guests read public data but cannot read pending posts or profiles',async()=>{
  const db=env.unauthenticatedContext().firestore();
  await assertSucceeds(getDoc(doc(db,'publications','active')));
  await assertFails(getDoc(doc(db,'publications','private')));
  await assertFails(getDoc(doc(db,'users','owner')));
  await assertSucceeds(getDoc(doc(db,'announcements','public')));
  await assertFails(getDoc(doc(db,'announcements','draft')));
});
test('Public feed query is permitted, unrestricted collection reads are denied',async()=>{
  const db=env.unauthenticatedContext().firestore();
  await assertSucceeds(getDocs(query(collection(db,'publications'),
    where('status','in',['approved','resolved']),orderBy('createdAt','desc'),limit(60))));
  await assertFails(getDocs(collection(db,'publications')));
});
test('Users cannot create or promote an administrator profile',async()=>{
  const db=env.authenticatedContext('new',{email:'new@example.invalid'}).firestore();
  await assertFails(setDoc(doc(db,'users','new'),{
    displayName:'New',email:'new@example.invalid',role:'admin'}));
  await assertSucceeds(setDoc(doc(db,'users','new'),{
    displayName:'New',email:'new@example.invalid',role:'user'}));
  await assertFails(updateDoc(doc(db,'users','new'),{role:'admin'}));
  await assertSucceeds(updateDoc(doc(db,'users','new'),{displayName:'Updated'}));
});
test('Publication creation requires authentication, ownership, pending state and valid fields',async()=>{
  const guest=env.unauthenticatedContext().firestore();
  const owner=env.authenticatedContext('owner').firestore();
  await assertFails(setDoc(doc(guest,'publications','guest'),record()));
  await assertFails(setDoc(doc(owner,'publications','spoof'),record('other')));
  await assertFails(setDoc(doc(owner,'publications','self-approved'),record('owner','approved')));
  await assertFails(setDoc(doc(owner,'publications','extra'),{...record(),secret:'no'}));
  await assertSucceeds(setDoc(doc(owner,'publications','created'),record()));
});
test('Base64 size, alphabet and document field types are enforced on the server',async()=>{
  const db=env.authenticatedContext('owner').firestore();
  await assertSucceeds(setDoc(doc(db,'publications','max-image'),{
    ...record(),imageBase64:'AAAA'.repeat(61440)}));
  await assertFails(setDoc(doc(db,'publications','huge-image'),{
    ...record(),imageBase64:'AAAA'.repeat(61441)}));
  await assertFails(setDoc(doc(db,'publications','bad-image'),{
    ...record(),imageBase64:'data:image/jpeg;base64,!!!!'}));
  await assertFails(setDoc(doc(db,'publications','bad-title'),{...record(),title:42}));
});
test('Only administrators approve; owners may resolve approved posts',async()=>{
  const owner=env.authenticatedContext('owner').firestore();
  const admin=env.authenticatedContext('admin').firestore();
  const other=env.authenticatedContext('other').firestore();
  await assertFails(updateDoc(doc(owner,'publications','private'),{status:'approved'}));
  await assertFails(updateDoc(doc(other,'publications','private'),{status:'resolved'}));
  await assertSucceeds(updateDoc(doc(admin,'publications','private'),{status:'approved'}));
  await assertSucceeds(updateDoc(doc(owner,'publications','private'),{status:'resolved'}));
});
test('Edits return to review, and immutable ownership/date cannot be changed',async()=>{
  const owner=env.authenticatedContext('owner').firestore();
  await assertFails(updateDoc(doc(owner,'publications','active'),{title:'Cambio sin revisar'}));
  await assertSucceeds(updateDoc(doc(owner,'publications','active'),{
    title:'Cambio revisable',status:'pending'}));
  await assertFails(updateDoc(doc(owner,'publications','active'),{authorId:'other'}));
  await assertFails(updateDoc(doc(owner,'publications','active'),{createdAt:Timestamp.now()}));
});
test('Only administrators manage announcements; owners cannot delete someone else post',async()=>{
  const owner=env.authenticatedContext('owner').firestore();
  const admin=env.authenticatedContext('admin').firestore();
  const other=env.authenticatedContext('other').firestore();
  await assertFails(updateDoc(doc(owner,'announcements','public'),{title:'No permitido'}));
  await assertSucceeds(updateDoc(doc(admin,'announcements','public'),{title:'Actualizado'}));
  await assertFails(deleteDoc(doc(other,'publications','created')));
  await assertSucceeds(deleteDoc(doc(owner,'publications','created')));
});
test('Actual Authentication emulator and Firestore complete an end-to-end owner flow',async()=>{
  const app=initializeApp({projectId,apiKey:'fake-api-key',appId:'local-mvp'},'flow');
  const auth=getAuth(app);connectAuthEmulator(auth,'http://127.0.0.1:9099',{disableWarnings:true});
  const db=getFirestore(app);connectFirestoreEmulator(db,'127.0.0.1',8080);
  try{
    const email='mvp-flow@example.invalid',password='Local-test-12345';
    const {user}=await createUserWithEmailAndPassword(auth,email,password);
    await setDoc(doc(db,'users',user.uid),{displayName:'Local test',email,role:'user'});
    await setDoc(doc(db,'publications','flow-post'),record(user.uid));
    await assertSucceeds(getDoc(doc(db,'publications','flow-post')));
    await assertFails(updateDoc(doc(db,'users',user.uid),{role:'admin'}));
    await signOut(auth);
    await assertFails(getDoc(doc(db,'publications','flow-post')));
    await signInWithEmailAndPassword(auth,email,password);
    await updateDoc(doc(db,'publications','flow-post'),{title:'Editado'});
    await deleteDoc(doc(db,'publications','flow-post'));
    await deleteUser(auth.currentUser);
  }finally{await deleteApp(app);}
});