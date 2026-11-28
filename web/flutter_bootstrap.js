// Flutter web yukleyicisi — ozellestirilmis.
//
// Flutter bu dosyayi derleme sirasinda sablon olarak isliyor: asagidaki
// iki jetonun yerine yukleyici kodunu ve derleme ayarlarini koyuyor.
// Jetonlari yorum icinde de degistirdigi icin burada adlariyla
// yazmiyorum; yoksa araya giren cok satirli kod yorumu bozup dosyayi
// sozdizimi hatasina dusuruyor.
//
// Dosya varsa Flutter kendi varsayilanini uretmiyor, bu yuzden iki sey
// icin burada:
//
// 1. Motor `#phone` elemaninin icine yerlesiyor — oyun masaustunde
//    telefon cercevesi icinde duruyor, sayfanin tamamina yayilmiyor.
// 2. `canvasKitBaseUrl` veriliyor. Verilmezse Flutter CanvasKit'i
//    Google CDN'inden cekiyor; biz derlemeye gomulu kopyayi
//    kullaniyoruz, boylece oyun disaridan hicbir sey indirmiyor.

{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    canvasKitBaseUrl: 'canvaskit/',
  },
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine({
      hostElement: document.querySelector('#phone'),
    });

    // Yukleme ekranini motor hazir olunca kaldir.
    const loading = document.querySelector('#loading');
    if (loading) loading.remove();

    await appRunner.runApp();
  },
});
