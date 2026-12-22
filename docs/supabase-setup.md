# Supabase 연결하기 (로그인·회원가입·구글 로그인)

앱 코드는 준비되어 있다. 아래를 마치면 로그인 화면의 '서버 연결 전' 안내가 사라지고 실제로 로그인된다.
(웍앤샷 원본 `wok-and-shot/docs/supabase-setup.md`를 Flutter에 맞게 고쳤다.)

## 지금 상태 (2026-12-22)
- 프로젝트 `wok-and-shot`(ref `bhkifapriztthftdtiai`, 서울 리전) 생성 완료
- `supabase/schema.sql` 적용 완료 (테이블 5개, RLS, 권한, `weekly_ranking`)
- `env.json` 작성 완료 (URL + publishable key)
- URL Configuration(`http://localhost:8080`), Confirm email 끄기 완료 — 이메일 회원가입 → 셰프 등록 → 타이틀 동작 확인
- 남은 것: 4번 구글 로그인

## 1. 프로젝트 만들기
1. https://supabase.com/dashboard 에서 New project. 무료 요금제는 프로젝트 2개까지다.
2. SQL Editor에 `supabase/schema.sql` 내용을 붙여 넣고 Run. 테이블 5개와 보안 규칙(RLS), `weekly_ranking` 함수가 만들어진다.

## 2. 키 파일 만들기 (`env.json`)
1. `env.example.json`을 복사해 `env.json`으로 이름을 바꾼다. `env.json`은 git에 올라가지 않는다.
2. Project Settings → API Keys의 Project URL과 publishable key(`sb_publishable_...`, 또는 예전 anon public key)를 넣는다.
   - 이 키는 브라우저에 공개되어도 되는 키다. 데이터는 RLS가 막는다.
   - `service_role` / secret 키는 절대 넣지 않는다.
3. 실행:
   ```
   flutter run -d chrome --web-port 8080 --dart-define-from-file=env.json
   ```
   포트를 8080으로 고정해야 아래 리디렉션 주소와 맞는다.

## 3. 이메일 회원가입
- Authentication → Sign In / Providers → Email이 켜져 있으면 된다.
- 'Confirm email'이 켜져 있으면 가입 뒤 인증 메일의 링크를 눌러야 로그인된다(화면에 안내가 뜬다). 개발 중에는 꺼 두면 바로 로그인된다.
- Authentication → URL Configuration
  - Site URL: `http://localhost:8080`
  - Redirect URLs에 `http://localhost:8080/**` 추가 (배포하면 배포 주소도 추가)

## 4. 구글 로그인
1. Google Cloud Console → API 및 서비스 → OAuth 동의 화면 설정 → 사용자 인증 정보 → OAuth 클라이언트 ID(웹 애플리케이션).
2. 승인된 리디렉션 URI: `https://<project-ref>.supabase.co/auth/v1/callback`
3. 받은 Client ID / Client Secret을 Supabase → Authentication → Sign In / Providers → Google에 넣고 켠다.

## 흐름
- 로그인 화면: 이메일 로그인 / 회원가입(오른쪽 아래 나무판으로 전환) / 구글 로그인
- 처음 로그인한 사용자(profiles 행 없음) → 셰프 등록에서 닉네임·모자를 정하면 profiles 행이 생긴다 → 타이틀
- 화면 전환은 `lib/session/page/session_gate.dart`가 로그인 상태를 보고 정한다.
