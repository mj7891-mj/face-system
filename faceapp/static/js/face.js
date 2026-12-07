let facePersonId = null;
let faceCamStream = null;
let faceCamPersonId = null;
let faceCamModal = null;

/* ---------- 方式一：上传照片录入 ---------- */
function pickFace(personId) {
  facePersonId = personId;
  const input = document.getElementById('face-file');
  input.value = '';       // 允许重复选择同一张文件
  input.click();
}

async function uploadFace(event) {
  const file = event.target.files[0];
  if (!file) return;
  const formData = new FormData();
  formData.append('person_id', facePersonId);
  formData.append('image', file);
  toast('正在检测人脸，请稍候…');
  try {
    const res = await postForm('/api/face/register/', formData);
    if (!res.status) {
      toast(res.error || '录入失败', 'error');
      return;
    }
    if (res.data.result !== 'ok') {
      toast(res.data.message, 'error');
      return;
    }
    toast(res.data.message, 'success');
    loadList(currentPage);
  } catch (error) {
    toast('网络异常，请检查服务是否启动', 'error');
  }
}

async function deleteFace(personId) {
  if (!confirm('删除后该人员无法被识别，确定继续？')) return;
  const res = await postForm('/api/face/' + personId + '/delete/', new FormData());
  if (!res.status) {
    toast(res.error || '删除失败', 'error');
    return;
  }
  toast('已删除人脸特征', 'success');
  loadList(currentPage);
}

/* ---------- 方式二：摄像头现场拍照录入 ---------- */
function openFaceCamera(personId) {
  faceCamPersonId = personId;
  const person = personCache[personId];
  document.getElementById('face-camera-title').textContent =
    '摄像头录入人脸' + (person ? '：' + person.code + ' ' + person.name : '');
  if (!faceCamModal) {
    faceCamModal = new bootstrap.Modal(document.getElementById('face-camera-modal'));
  }
  faceCamModal.show();
  startFaceCamera();
}

async function startFaceCamera() {
  const shot = document.getElementById('face-cam-shot');
  const video = document.getElementById('face-video');
  if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
    toast('当前浏览器不支持摄像头调用，请使用 Chrome/Edge 并通过 localhost 访问', 'error');
    return;
  }
  try {
    faceCamStream = await navigator.mediaDevices.getUserMedia({
      video: {width: {ideal: 1280}, height: {ideal: 720}, facingMode: 'user'},
      audio: false
    });
  } catch (error) {
    const tips = {
      NotAllowedError: '摄像头权限被拒绝，请点击地址栏左侧图标允许摄像头',
      NotFoundError: '未检测到摄像头设备',
      NotReadableError: '摄像头被其他程序（或另一个标签页的识别页）占用，请关闭后重试'
    };
    toast(tips[error.name] || ('无法打开摄像头：' + error.message), 'error');
    return;
  }
  video.srcObject = faceCamStream;
  await video.play();
  shot.disabled = false;
}

function stopFaceCamera() {
  const video = document.getElementById('face-video');
  if (faceCamStream) {
    faceCamStream.getTracks().forEach(function (track) { track.stop(); });
    faceCamStream = null;
  }
  video.srcObject = null;
  document.getElementById('face-cam-shot').disabled = true;
}

async function shootFace() {
  const video = document.getElementById('face-video');
  const canvas = document.getElementById('face-canvas');
  const shot = document.getElementById('face-cam-shot');
  if (!faceCamStream || !video.videoWidth) {
    toast('摄像头还没准备好，请稍等或重新打开', 'error');
    return;
  }
  canvas.width = video.videoWidth;
  canvas.height = video.videoHeight;
  canvas.getContext('2d').drawImage(video, 0, 0, canvas.width, canvas.height);
  shot.disabled = true;
  shot.textContent = '录入中…';
  const blob = await new Promise(function (resolve) {
    canvas.toBlob(resolve, 'image/jpeg', 0.92);
  });
  const formData = new FormData();
  formData.append('person_id', faceCamPersonId);
  formData.append('image', blob, 'capture.jpg');
  try {
    const res = await postForm('/api/face/register/', formData);
    if (!res.status) {
      toast(res.error || '录入失败', 'error');
      return;
    }
    if (res.data.result !== 'ok') {
      toast(res.data.message, 'error');
      return;
    }
    toast(res.data.message, 'success');
    loadList(currentPage);
    // 多录一张不同角度（侧脸/微抬头）能明显提高现场识别率，顺手引导一下
    const count = res.data.templates || 1;
    if (count < 3 && confirm('已录入第 ' + count + ' 张模板。\n换个角度（微微侧脸、抬头或低头）再录一张，现场识别会更稳，要继续吗？')) {
      return;       // 弹窗保持打开，摄像头不释放，直接再拍一张
    }
    if (faceCamModal) faceCamModal.hide();
  } catch (error) {
    toast('网络异常，请检查服务是否启动', 'error');
  } finally {
    shot.textContent = '拍照并录入';
    shot.disabled = !faceCamStream;
  }
}

document.addEventListener('DOMContentLoaded', function () {
  document.getElementById('face-file').addEventListener('change', uploadFace);
  document.getElementById('face-cam-shot').addEventListener('click', shootFace);
  document.getElementById('face-camera-modal').addEventListener('hidden.bs.modal', stopFaceCamera);
});