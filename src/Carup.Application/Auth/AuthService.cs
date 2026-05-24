using System.Net.Mail;
using Carup.Application.Abstractions;
using Carup.Domain.Entities;
using Carup.Shared.Contracts;
using Carup.Shared.Exceptions;

namespace Carup.Application.Auth;

public sealed class AuthService
{
    private readonly IUserRepository _userRepository;
    private readonly IPasswordHashService _passwordHashService;
    private readonly IJwtTokenService _jwtTokenService;

    public AuthService(
        IUserRepository userRepository,
        IPasswordHashService passwordHashService,
        IJwtTokenService jwtTokenService)
    {
        _userRepository = userRepository;
        _passwordHashService = passwordHashService;
        _jwtTokenService = jwtTokenService;
    }

    public async Task<AuthResponseContract> RegisterAsync(RegisterRequest request, CancellationToken cancellationToken)
    {
        ValidateRegistration(request);

        if (await _userRepository.ExistsByEmailAsync(request.Email, cancellationToken))
        {
            throw AppException.BadRequest("Este e-mail ja esta cadastrado.");
        }

        var user = User.Create(
            request.Name,
            request.Email,
            _passwordHashService.Hash(request.Password));

        await _userRepository.AddAsync(user, cancellationToken);

        return _jwtTokenService.Generate(user);
    }

    public async Task<AuthResponseContract> LoginAsync(LoginRequest request, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(request.Email) || string.IsNullOrWhiteSpace(request.Password))
        {
            throw AppException.BadRequest("E-mail e senha sao obrigatorios.");
        }

        var user = await _userRepository.GetByEmailAsync(request.Email, cancellationToken);

        if (user is null || !_passwordHashService.Verify(user.PasswordHash, request.Password))
        {
            throw AppException.Unauthorized("Credenciais invalidas.");
        }

        return _jwtTokenService.Generate(user);
    }

    private static void ValidateRegistration(RegisterRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Name))
        {
            throw AppException.BadRequest("Informe o nome.");
        }

        if (request.Name.Trim().Length < 3)
        {
            throw AppException.BadRequest("O nome precisa ter pelo menos 3 caracteres.");
        }

        if (string.IsNullOrWhiteSpace(request.Email))
        {
            throw AppException.BadRequest("Informe o e-mail.");
        }

        try
        {
            _ = new MailAddress(request.Email);
        }
        catch
        {
            throw AppException.BadRequest("Informe um e-mail valido.");
        }

        if (string.IsNullOrWhiteSpace(request.Password) || request.Password.Length < 6)
        {
            throw AppException.BadRequest("A senha precisa ter pelo menos 6 caracteres.");
        }
    }
}
